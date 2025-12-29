//
//  GreetingAnswers.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

enum Relationship: String, Codable, CaseIterable {
    case family = "семья"
    case closeFriend = "близкий друг"
    case friend = "приятель"
    case colleague = "коллега"
    case manager = "руководитель"
    case client = "клиент"
    
    var displayName: String {
        rawValue
    }
}

enum Addressing: String, Codable, CaseIterable {
    case informal = "ты"
    case formal = "вы"
    case neutral = "нейтрально"
    
    var displayName: String {
        rawValue
    }
}

enum Vector: String, Codable, CaseIterable {
    case sincere = "искренне"
    case respectful = "уважительно"
    case motivational = "мотивационно"
    case epic = "эпично"
    
    var displayName: String {
        rawValue
    }
}

enum Length: String, Codable, CaseIterable {
    case short = "коротко"
    case medium = "средне"
    case toast = "тост"
    case card = "открытка"
    case business = "деловое"
    
    var displayName: String {
        rawValue
    }
}

struct GreetingAnswers: Codable {
    var relationship: Relationship
    var addressing: Addressing
    var humorLevel: Int // 0..3
    var vector: Vector
    var length: Length
    var personalTouch: String
    var boundaries: String
    
    init(
        relationship: Relationship = .friend,
        addressing: Addressing = .informal,
        humorLevel: Int = 1,
        vector: Vector = .sincere,
        length: Length = .medium,
        personalTouch: String = "",
        boundaries: String = ""
    ) {
        self.relationship = relationship
        self.addressing = addressing
        self.humorLevel = max(0, min(3, humorLevel))
        self.vector = vector
        self.length = length
        self.personalTouch = personalTouch
        self.boundaries = boundaries
    }
}

