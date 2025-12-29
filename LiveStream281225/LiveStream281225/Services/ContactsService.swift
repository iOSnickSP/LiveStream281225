//
//  ContactsService.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import Contacts
import Combine

@MainActor
final class ContactsService: ObservableObject {
    static let shared = ContactsService()
    
    @Published var authorizationStatus: CNAuthorizationStatus = .notDetermined
    @Published var contacts: [ContactCandidate] = []
    
    private let store = CNContactStore()
    
    private init() {
        authorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
    }
    
    func requestAuthorization() async -> Bool {
        print("🔐 [ContactsService] Requesting authorization...")
        do {
            let granted = try await store.requestAccess(for: .contacts)
            authorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
            print("🔐 [ContactsService] Authorization granted: \(granted), status: \(authorizationStatus.rawValue)")
            if granted {
                await loadContacts()
            }
            return granted
        } catch {
            print("❌ [ContactsService] Authorization error: \(error)")
            return false
        }
    }
    
    func loadContacts() async {
        print("📇 [ContactsService] loadContacts() called, authorizationStatus: \(authorizationStatus.rawValue)")
        guard authorizationStatus == .authorized else {
            print("⚠️ [ContactsService] Authorization not granted, skipping load")
            return
        }
        
        // Загружаем контакты в фоновом потоке, чтобы не блокировать UI
        let loadedContacts = await Task.detached { [store] in
            print("📇 [ContactsService] Starting contact enumeration in background thread")
            // Запрашиваем все необходимые ключи для ContactCandidate
            let keysToFetch: [CNKeyDescriptor] = [
                CNContactIdentifierKey as CNKeyDescriptor,
                CNContactGivenNameKey as CNKeyDescriptor,
                CNContactFamilyNameKey as CNKeyDescriptor,
                CNContactMiddleNameKey as CNKeyDescriptor,
                CNContactNamePrefixKey as CNKeyDescriptor,
                CNContactNameSuffixKey as CNKeyDescriptor,
                CNContactNicknameKey as CNKeyDescriptor,
                CNContactBirthdayKey as CNKeyDescriptor
            ]
            
            var contacts: [ContactCandidate] = []
            var totalContactsChecked = 0
            var contactsWithBirthday = 0
            var contactsWithInvalidBirthday = 0
            
            do {
                let request = CNContactFetchRequest(keysToFetch: keysToFetch)
                
                try store.enumerateContacts(with: request) { contact, stop in
                    totalContactsChecked += 1
                    
                    // Проверяем наличие дня рождения - свойство уже запрошено в keysToFetch
                    if let birthday = contact.birthday {
                        if birthday.day != nil && birthday.month != nil {
                            let candidate = ContactCandidate(contact: contact)
                            contacts.append(candidate)
                            contactsWithBirthday += 1
                            
                            if contactsWithBirthday <= 5 {
                                print("✅ [ContactsService] Found contact with birthday: \(candidate.displayName), month: \(birthday.month ?? 0), day: \(birthday.day ?? 0), year: \(birthday.year?.description ?? "nil")")
                            }
                        } else {
                            contactsWithInvalidBirthday += 1
                            if contactsWithInvalidBirthday <= 3 {
                                print("⚠️ [ContactsService] Contact has birthday but missing day/month: \(contact.givenName) \(contact.familyName), birthday: \(birthday)")
                            }
                        }
                    }
                }
                
                print("📊 [ContactsService] Enumeration complete:")
                print("   - Total contacts checked: \(totalContactsChecked)")
                print("   - Contacts with valid birthday: \(contactsWithBirthday)")
                print("   - Contacts with invalid birthday: \(contactsWithInvalidBirthday)")
                
            } catch {
                print("❌ [ContactsService] Error loading contacts: \(error)")
            }
            
            // Сортируем по ближайшему ДР в фоновом потоке
            // Используем локальный календарь для вычислений
            let calendar = Calendar.current
            let now = Date()
            let currentYear = calendar.component(.year, from: now)
            let currentMonth = calendar.component(.month, from: now)
            let currentDay = calendar.component(.day, from: now)
            
            print("📅 [ContactsService] Current date: \(currentYear)-\(currentMonth)-\(currentDay)")
            
            // Вычисляем дни до ДР напрямую, без использования computed property
            func daysUntilBirthday(for contact: ContactCandidate) -> Int? {
                // Всегда вычисляем следующее ближайшее ДР, игнорируя год рождения
                var nextBirthday: Date?
                
                // Пробуем ДР в текущем году
                if let thisYear = calendar.date(from: DateComponents(year: currentYear, month: contact.birthdayMonth, day: contact.birthdayDay)) {
                    let thisYearStart = calendar.startOfDay(for: thisYear)
                    let nowStart = calendar.startOfDay(for: now)
                    
                    if thisYearStart >= nowStart {
                        // ДР в этом году еще не прошел или сегодня
                        nextBirthday = thisYear
                    } else {
                        // ДР в этом году уже прошел, берем следующий год
                        nextBirthday = calendar.date(from: DateComponents(year: currentYear + 1, month: contact.birthdayMonth, day: contact.birthdayDay))
                    }
                } else {
                    // Если не удалось создать дату в текущем году (например, 29 февраля), пробуем следующий год
                    nextBirthday = calendar.date(from: DateComponents(year: currentYear + 1, month: contact.birthdayMonth, day: contact.birthdayDay))
                }
                
                guard let next = nextBirthday else { return nil }
                let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: next)).day
                return days
            }
            
            contacts.sort { contact1, contact2 in
                guard let days1 = daysUntilBirthday(for: contact1),
                      let days2 = daysUntilBirthday(for: contact2) else {
                    return false
                }
                return days1 < days2
            }
            
            // Логируем первые несколько контактов после сортировки
            print("📋 [ContactsService] Sorted contacts (first 10):")
            for (index, contact) in contacts.prefix(10).enumerated() {
                let daysUntil = daysUntilBirthday(for: contact)
                print("   \(index + 1). \(contact.displayName) - ДР: \(contact.birthdayMonth)/\(contact.birthdayDay)\(contact.birthdayYear != nil ? "/\(contact.birthdayYear!)" : "") - дней до ДР: \(daysUntil?.description ?? "nil")")
            }
            
            return contacts
        }.value
        
        // Обновляем UI на главном потоке
        print("✅ [ContactsService] Updating contacts array with \(loadedContacts.count) contacts")
        self.contacts = loadedContacts
        print("✅ [ContactsService] Contacts updated. Today: \(getContactsForToday().count), Soon (7d): \(getContactsForSoon().count), Next (30d): \(getContactsForNext().count)")
    }
    
    func getContactsForToday() -> [ContactCandidate] {
        contacts.filter { $0.isToday }
    }
    
    func getContactsForSoon(days: Int = 7) -> [ContactCandidate] {
        contacts.filter { contact in
            guard let daysUntil = contact.daysUntilBirthday else { return false }
            return daysUntil > 0 && daysUntil <= days
        }
    }
    
    func getContactsForNext(days: Int = 30) -> [ContactCandidate] {
        contacts.filter { contact in
            guard let daysUntil = contact.daysUntilBirthday else { return false }
            return daysUntil > 0 && daysUntil <= days
        }
    }
}

