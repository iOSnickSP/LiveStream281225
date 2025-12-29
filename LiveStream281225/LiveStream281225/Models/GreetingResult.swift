//
//  GreetingResult.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

struct GreetingResult: Identifiable, Codable {
    let id: String
    let contactId: String
    let plainText: String
    let createdAt: Date
    let usedAnswersSnapshot: GreetingAnswers
    
    init(contactId: String, plainText: String, answers: GreetingAnswers) {
        self.id = UUID().uuidString
        self.contactId = contactId
        self.plainText = plainText
        self.createdAt = Date()
        self.usedAnswersSnapshot = answers
    }
}

