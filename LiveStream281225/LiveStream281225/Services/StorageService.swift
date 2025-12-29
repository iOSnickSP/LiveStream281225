//
//  StorageService.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

final class StorageService {
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private enum Keys {
        static let settings = "app_settings"
        static let calendarLinks = "calendar_links"
        static let greetingResults = "greeting_results"
    }
    
    private init() {}
    
    // MARK: - Settings
    
    func saveSettings(_ settings: AppSettings) {
        if let data = try? encoder.encode(settings) {
            userDefaults.set(data, forKey: Keys.settings)
        }
    }
    
    func loadSettings() -> AppSettings {
        guard let data = userDefaults.data(forKey: Keys.settings),
              let settings = try? decoder.decode(AppSettings.self, from: data) else {
            return AppSettings.default
        }
        return settings
    }
    
    // MARK: - Calendar Links
    
    func saveCalendarLink(_ link: CalendarLink) {
        var links = loadCalendarLinks()
        links.removeAll { $0.contactId == link.contactId }
        links.append(link)
        
        if let data = try? encoder.encode(links) {
            userDefaults.set(data, forKey: Keys.calendarLinks)
        }
    }
    
    func loadCalendarLinks() -> [CalendarLink] {
        guard let data = userDefaults.data(forKey: Keys.calendarLinks),
              let links = try? decoder.decode([CalendarLink].self, from: data) else {
            return []
        }
        return links
    }
    
    func getCalendarLink(for contactId: String) -> CalendarLink? {
        loadCalendarLinks().first { $0.contactId == contactId }
    }
    
    func deleteCalendarLink(for contactId: String) {
        var links = loadCalendarLinks()
        links.removeAll { $0.contactId == contactId }
        
        if let data = try? encoder.encode(links) {
            userDefaults.set(data, forKey: Keys.calendarLinks)
        }
    }
    
    // MARK: - Greeting Results
    
    func saveGreetingResult(_ result: GreetingResult) {
        var results = loadGreetingResults()
        results.append(result)
        
        // Храним последние 100 результатов
        if results.count > 100 {
            results = Array(results.suffix(100))
        }
        
        if let data = try? encoder.encode(results) {
            userDefaults.set(data, forKey: Keys.greetingResults)
        }
    }
    
    func loadGreetingResults() -> [GreetingResult] {
        guard let data = userDefaults.data(forKey: Keys.greetingResults),
              let results = try? decoder.decode([GreetingResult].self, from: data) else {
            return []
        }
        return results
    }
    
    func getGreetingResults(for contactId: String) -> [GreetingResult] {
        loadGreetingResults().filter { $0.contactId == contactId }
            .sorted { $0.createdAt > $1.createdAt }
    }
}

