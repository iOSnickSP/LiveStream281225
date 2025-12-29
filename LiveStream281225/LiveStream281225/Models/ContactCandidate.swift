//
//  ContactCandidate.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import Contacts

struct ContactCandidate: Identifiable, Codable {
    let id: String
    let contactId: String
    let displayName: String
    let birthdayMonth: Int
    let birthdayDay: Int
    let birthdayYear: Int?
    
    var nextBirthday: Date? {
        let calendar = Calendar.current
        let now = Date()
        let currentYear = calendar.component(.year, from: now)
        
        // Всегда вычисляем следующее ближайшее ДР, игнорируя год рождения
        var components = DateComponents()
        components.month = birthdayMonth
        components.day = birthdayDay
        
        // Пробуем ДР в текущем году
        components.year = currentYear
        if let thisYearBirthday = calendar.date(from: components) {
            let thisYearStart = calendar.startOfDay(for: thisYearBirthday)
            let nowStart = calendar.startOfDay(for: now)
            
            if thisYearStart >= nowStart {
                // ДР в этом году еще не прошел или сегодня
                return thisYearBirthday
            }
        }
        
        // ДР в этом году уже прошел, берем следующий год
        components.year = currentYear + 1
        return calendar.date(from: components)
    }
    
    var daysUntilBirthday: Int? {
        guard let next = nextBirthday else { return nil }
        let calendar = Calendar.current
        let now = Date()
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: next)).day
        return days
    }
    
    var isToday: Bool {
        daysUntilBirthday == 0
    }
    
    init(contact: CNContact) {
        self.id = UUID().uuidString
        self.contactId = contact.identifier
        
        // Формируем имя вручную, чтобы не требовать дополнительные ключи для CNContactFormatter
        var nameComponents: [String] = []
        if !contact.givenName.isEmpty {
            nameComponents.append(contact.givenName)
        }
        if !contact.familyName.isEmpty {
            nameComponents.append(contact.familyName)
        }
        self.displayName = nameComponents.isEmpty ? "Unknown" : nameComponents.joined(separator: " ")
        
        if let birthday = contact.birthday {
            self.birthdayMonth = birthday.month ?? 1
            self.birthdayDay = birthday.day ?? 1
            self.birthdayYear = birthday.year
        } else {
            self.birthdayMonth = 1
            self.birthdayDay = 1
            self.birthdayYear = nil
        }
    }
}

