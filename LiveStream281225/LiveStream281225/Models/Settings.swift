//
//  Settings.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

struct AppSettings: Codable {
    var notificationTime: DateComponents // дефолт 10:00
    var defaultAnswers: GreetingAnswers
    var allowLateGenerationDays: Int // дефолт 0
    var googleEnabled: Bool
    var googleReminderPrefs: GoogleReminderPreferences
    var attachTextToEvent: Bool
    var hasCompletedOnboarding: Bool
    
    struct GoogleReminderPreferences: Codable {
        var reminder7Days: Bool
        var reminder1Day: Bool
        var reminderDayOf: Bool
        
        init(reminder7Days: Bool = true, reminder1Day: Bool = true, reminderDayOf: Bool = true) {
            self.reminder7Days = reminder7Days
            self.reminder1Day = reminder1Day
            self.reminderDayOf = reminderDayOf
        }
    }
    
    static var `default`: AppSettings {
        var components = DateComponents()
        components.hour = 10
        components.minute = 0
        
        return AppSettings(
            notificationTime: components,
            defaultAnswers: GreetingAnswers(),
            allowLateGenerationDays: 0,
            googleEnabled: false,
            googleReminderPrefs: GoogleReminderPreferences(),
            attachTextToEvent: false,
            hasCompletedOnboarding: false
        )
    }
}

