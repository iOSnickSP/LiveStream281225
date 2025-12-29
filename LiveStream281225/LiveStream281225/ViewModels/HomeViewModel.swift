//
//  HomeViewModel.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var todayContacts: [ContactCandidate] = []
    @Published var soonContacts: [ContactCandidate] = []
    @Published var nextContacts: [ContactCandidate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let contactsService = ContactsService.shared
    private let storageService = StorageService.shared
    
    init() {
        Task {
            await loadContacts()
        }
    }
    
    func loadContacts() async {
        print("🏠 [HomeViewModel] loadContacts() called")
        isLoading = true
        errorMessage = nil
        
        await contactsService.loadContacts()
        
        print("🏠 [HomeViewModel] Contacts loaded: \(contactsService.contacts.count) total")
        
        todayContacts = contactsService.getContactsForToday()
        soonContacts = contactsService.getContactsForSoon(days: 7)
        nextContacts = contactsService.getContactsForNext(days: 30)
        
        print("🏠 [HomeViewModel] Filtered contacts:")
        print("   - Today: \(todayContacts.count)")
        print("   - Soon (7 days): \(soonContacts.count)")
        print("   - Next (30 days): \(nextContacts.count)")
        
        if !soonContacts.isEmpty {
            print("🏠 [HomeViewModel] Soon contacts details:")
            for contact in soonContacts.prefix(5) {
                print("   - \(contact.displayName): \(contact.birthdayMonth)/\(contact.birthdayDay), days until: \(contact.daysUntilBirthday?.description ?? "nil")")
            }
        }
        
        isLoading = false
        
        // Обновляем уведомления
        let settings = storageService.loadSettings()
        await NotificationService.shared.scheduleNotifications(
            for: contactsService.contacts,
            settings: settings
        )
    }
    
    func refresh() async {
        await loadContacts()
    }
    
    func canGenerateGreeting(for contact: ContactCandidate) -> Bool {
        guard let daysUntil = contact.daysUntilBirthday else { return false }
        
        // Разрешаем генерацию за 3 дня до ДР и до конца дня рождения (включительно)
        // daysUntil == 0 означает сегодня (день ДР)
        // daysUntil < 0 означает что ДР уже прошел сегодня (но еще в пределах дня)
        // daysUntil от 1 до 3 означает за 1-3 дня до ДР
        
        if daysUntil <= 0 {
            // Сегодня ДР или ДР уже прошел сегодня (но еще в пределах дня)
            return true
        }
        
        // Разрешаем за 3 дня до ДР
        if daysUntil <= 3 {
            return true
        }
        
        return false
    }
}

