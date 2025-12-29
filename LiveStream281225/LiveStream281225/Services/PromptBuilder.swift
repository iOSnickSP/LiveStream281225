//
//  PromptBuilder.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation

struct PromptBuilder {
    static func buildPrompt(name: String, answers: GreetingAnswers) -> String {
        let relationship = answers.relationship.displayName
        let addressing = answers.addressing.displayName
        let humorLevel = answers.humorLevel
        let vector = answers.vector.displayName
        let length = answers.length.displayName
        let personalTouch = answers.personalTouch.isEmpty ? "не указано" : answers.personalTouch
        let boundaries = answers.boundaries.isEmpty ? "нет ограничений" : answers.boundaries
        
        return """
        Ты — лучший друг и мастер коротких поздравлений: дерзко, смешно, но с любовью. Сгенерируй поздравление с днём рождения и выведи ТОЛЬКО текст поздравления (plain text), без заголовков, без пояснений, без списков, без кавычек, без markdown.
        
        Имя именинника: \(name)
        
        Входные данные:
        - Кто человек для меня: \(relationship)
        - Обращение: \(addressing) (ты/вы/нейтрально)
        - Уровень юмора: \(humorLevel) (0..3, где 3 = можно жестить/стёб)
        - Вектор: \(vector) (например: искренне/уважительно/мотивационно/эпично)
        - Длина: \(length) (коротко/средне/тост/открытка/деловое)
        - Что личного затронуть: \(personalTouch)
        - Ограничения (если есть): \(boundaries)
        
        Требования к стилю:
        1) Тон должен соответствовать RELATIONSHIP и ADDRESSING.
        2) Если HUMOR_LEVEL = 3: допускаются жёсткие дружеские подколы и стёб, но без унижения личности, без токсичности и без "вытаскивания грязи". Это должно звучать как "по-дружески, но с нажимом".
        3) VECTOR = "искренне": обязательно должно быть ощущение любви/поддержки и уважения под стёбом.
        4) PERSONAL_TOUCH — обязательно упомяни естественно и смешно/тепло (без объяснений что это такое).
        5) LENGTH = "средне": 4–6 предложений.
        6) Можно 1 эмодзи максимум (если уместно).
        7) Финал: призыв встретиться/отметить (коротко).
        
        Проверь перед выводом:
        - Текст не выглядит шаблонным.
        - Никаких мета-слов: "как ИИ", "вот поздравление", "сгенерировано", "вариант".
        - Выводи только готовый текст поздравления.
        
        ВАЖНО: используй нормальные пробелы.
        """
    }
}

