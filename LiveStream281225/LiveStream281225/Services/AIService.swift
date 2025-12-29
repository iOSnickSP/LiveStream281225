//
//  AIService.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

protocol AIServiceProtocol {
    func generateGreeting(
        for name: String,
        answers: GreetingAnswers
    ) async throws -> String
}

final class AIService: AIServiceProtocol {
    static let shared = AIService()
    
    private var _apiKey: String?
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    private init() {
        // API ключ из Keychain или переменной окружения
        _apiKey = KeychainService.shared.get(forKey: "openai_api_key") ?? ProcessInfo.processInfo.environment["OPENAI_API_KEY"]
    }
    
    private var apiKey: String? {
        _apiKey ?? KeychainService.shared.get(forKey: "openai_api_key")
    }
    
    func setAPIKey(_ key: String) {
        KeychainService.shared.save(key, forKey: "openai_api_key")
        _apiKey = key
    }
    
    func generateGreeting(
        for name: String,
        answers: GreetingAnswers
    ) async throws -> String {
        let results = try await generateMultipleGreetings(for: name, answers: answers, count: 1)
        return results.first ?? ""
    }
    
    func generateMultipleGreetings(
        for name: String,
        answers: GreetingAnswers,
        count: Int = 3
    ) async throws -> [String] {
        guard let apiKey = apiKey else {
            throw AIError.missingAPIKey
        }
        
        let prompt = PromptBuilder.buildPrompt(name: name, answers: answers)
        
        var results: [String] = []
        
        // Генерируем несколько вариантов параллельно
        await withTaskGroup(of: String?.self) { group in
            for i in 0..<count {
                group.addTask {
                    do {
                        let requestBody: [String: Any] = [
                            "model": "gpt-4o-mini",
                            "messages": [
                                [
                                    "role": "user",
                                    "content": prompt + "\n\nВариант \(i + 1). Сгенерируй уникальный вариант поздравления."
                                ]
                            ],
                            "temperature": 0.8 + Double(i) * 0.1, // Разная температура для разнообразия
                            "max_tokens": 500
                        ]
                        
                        guard let url = URL(string: self.baseURL) else {
                            return nil
                        }
                        
                        var request = URLRequest(url: url)
                        request.httpMethod = "POST"
                        request.setValue("Bearer \(self.apiKey ?? "")", forHTTPHeaderField: "Authorization")
                        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
                        
                        let (data, response) = try await URLSession.shared.data(for: request)
                        
                        guard let httpResponse = response as? HTTPURLResponse,
                              (200...299).contains(httpResponse.statusCode) else {
                            return nil
                        }
                        
                        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let choices = json["choices"] as? [[String: Any]],
                              let firstChoice = choices.first,
                              let message = firstChoice["message"] as? [String: Any],
                              let content = message["content"] as? String else {
                            return nil
                        }
                        
                        return self.cleanPlainText(content)
                    } catch {
                        return nil
                    }
                }
            }
            
            for await result in group {
                if let text = result, !text.isEmpty {
                    results.append(text)
                }
            }
        }
        
        if results.isEmpty {
            throw AIError.invalidResponse
        }
        
        return results
    }
    
    private func cleanPlainText(_ text: String) -> String {
        var cleaned = text
        
        // Убираем markdown код блоки
        cleaned = cleaned.replacingOccurrences(of: "```", with: "")
        cleaned = cleaned.replacingOccurrences(of: "**", with: "")
        cleaned = cleaned.replacingOccurrences(of: "*", with: "")
        
        // Убираем кавычки в начале/конце
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("\"") && cleaned.hasSuffix("\"") {
            cleaned = String(cleaned.dropFirst().dropLast())
        }
        if cleaned.hasPrefix("'") && cleaned.hasSuffix("'") {
            cleaned = String(cleaned.dropFirst().dropLast())
        }
        
        // Убираем мета-фразы
        let metaPhrases = [
            "Вот поздравление:",
            "Поздравление:",
            "Вот текст:",
            "Текст поздравления:",
            "Как ИИ",
            "Сгенерировано",
            "Вариант"
        ]
        
        for phrase in metaPhrases {
            cleaned = cleaned.replacingOccurrences(of: phrase, with: "", options: .caseInsensitive)
        }
        
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum AIError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case apiError
    case invalidResponse
    
    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API ключ не настроен"
        case .invalidURL:
            return "Неверный URL"
        case .apiError:
            return "Ошибка API"
        case .invalidResponse:
            return "Неверный ответ от сервера"
        }
    }
}

