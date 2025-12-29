//
//  NotificationService.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {}
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }
    
    func scheduleNotifications(for contacts: [ContactCandidate], settings: AppSettings) async {
        // Удаляем старые уведомления
        center.removeAllPendingNotificationRequests()
        
        let calendar = Calendar.current
        let notificationTime = settings.notificationTime
        
        for contact in contacts {
            guard let nextBirthday = contact.nextBirthday,
                  let daysUntil = contact.daysUntilBirthday else { continue }
            
            let birthdayDate = calendar.startOfDay(for: nextBirthday)
            
            // Уведомление за 7 дней
            if daysUntil > 7 {
                scheduleNotification(
                    id: "\(contact.contactId)_7days",
                    title: "Через 7 дней ДР у \(contact.displayName)",
                    body: "В день рождения помогу собрать текст.",
                    date: calendar.date(byAdding: .day, value: -7, to: birthdayDate),
                    time: notificationTime
                )
            }
            
            // Уведомление за 1 день
            if daysUntil > 1 {
                scheduleNotification(
                    id: "\(contact.contactId)_1day",
                    title: "Завтра ДР у \(contact.displayName)",
                    body: "Завтра задам 5 вопросов и дам готовый текст.",
                    date: calendar.date(byAdding: .day, value: -1, to: birthdayDate),
                    time: notificationTime
                )
            }
            
            // Уведомление в день ДР
            if daysUntil >= 0 {
                scheduleNotification(
                    id: "\(contact.contactId)_today",
                    title: "Сегодня ДР у \(contact.displayName)",
                    body: "Ответь на 5 вопросов — получишь текст.",
                    date: birthdayDate,
                    time: notificationTime,
                    userInfo: ["contactId": contact.contactId, "action": "generate"]
                )
            }
        }
    }
    
    private func scheduleNotification(
        id: String,
        title: String,
        body: String,
        date: Date?,
        time: DateComponents,
        userInfo: [String: Any] = [:]
    ) {
        guard let targetDate = date else { return }
        
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: targetDate)
        components.hour = time.hour ?? 10
        components.minute = time.minute ?? 0
        
        guard let triggerDate = calendar.date(from: components),
              triggerDate > Date() else { return }
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = userInfo
        
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func removeAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }
}

