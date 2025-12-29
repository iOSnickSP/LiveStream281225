//
//  QuestionsViewModel.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class QuestionsViewModel: ObservableObject {
    @Published var answers: GreetingAnswers
    @Published var isGenerating = false
    @Published var generatedTexts: [String] = []
    @Published var selectedTextIndex: Int = 0
    @Published var errorMessage: String?
    
    private let contact: ContactCandidate
    private let aiService = AIService.shared
    private let storageService = StorageService.shared
    
    init(contact: ContactCandidate) {
        self.contact = contact
        let settings = storageService.loadSettings()
        self.answers = settings.defaultAnswers
    }
    
    func generateWithDefaults() async {
        let settings = storageService.loadSettings()
        answers = settings.defaultAnswers
        await generate()
    }
    
    func generate() async {
        isGenerating = true
        errorMessage = nil
        generatedTexts = []
        selectedTextIndex = 0
        
        do {
            let texts = try await aiService.generateMultipleGreetings(
                for: contact.displayName,
                answers: answers,
                count: 3
            )
            
            generatedTexts = texts
            
            // Сохраняем первый результат
            if let firstText = texts.first {
                let result = GreetingResult(
                    contactId: contact.contactId,
                    plainText: firstText,
                    answers: answers
                )
                storageService.saveGreetingResult(result)
                
                // Опционально обновляем Google Calendar
                let settings = storageService.loadSettings()
                if settings.googleEnabled && settings.attachTextToEvent {
                    if let calendarLink = storageService.getCalendarLink(for: contact.contactId) {
                        try? await GoogleCalendarService.shared.updateEvent(
                            eventId: calendarLink.googleEventId,
                            description: firstText
                        )
                    }
                }
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isGenerating = false
    }
    
    var currentText: String? {
        guard !generatedTexts.isEmpty, selectedTextIndex < generatedTexts.count else {
            return nil
        }
        return generatedTexts[selectedTextIndex]
    }
}

