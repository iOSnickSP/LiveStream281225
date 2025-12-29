//
//  CalendarLink.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

struct CalendarLink: Codable {
    let contactId: String
    let googleEventId: String
    let lastSyncedAt: Date
    
    init(contactId: String, googleEventId: String) {
        self.contactId = contactId
        self.googleEventId = googleEventId
        self.lastSyncedAt = Date()
    }
}

