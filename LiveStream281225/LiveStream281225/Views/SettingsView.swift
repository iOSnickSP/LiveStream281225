//
//  SettingsView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct SettingsView: View {
    @State private var settings = StorageService.shared.loadSettings()
    @State private var notificationHour = 10
    @State private var notificationMinute = 0
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Уведомления") {
                    DatePicker(
                        "Время уведомлений",
                        selection: Binding(
                            get: {
                                var components = DateComponents()
                                components.hour = notificationHour
                                components.minute = notificationMinute
                                return Calendar.current.date(from: components) ?? Date()
                            },
                            set: {
                                let components = Calendar.current.dateComponents([.hour, .minute], from: $0)
                                notificationHour = components.hour ?? 10
                                notificationMinute = components.minute ?? 0
                                saveSettings()
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                    
                    Stepper(
                        "Разрешить генерацию ещё \(settings.allowLateGenerationDays) дн. после ДР",
                        value: $settings.allowLateGenerationDays,
                        in: 0...7
                    )
                    .onChange(of: settings.allowLateGenerationDays) { _, _ in
                        saveSettings()
                    }
                }
                
                Section("Google Calendar") {
                    Toggle("Включить Google Calendar", isOn: $settings.googleEnabled)
                        .onChange(of: settings.googleEnabled) { _, _ in
                            saveSettings()
                        }
                    
                    if settings.googleEnabled {
                        Toggle("Добавлять текст в описание события", isOn: $settings.attachTextToEvent)
                            .onChange(of: settings.attachTextToEvent) { _, _ in
                                saveSettings()
                            }
                    }
                }
                
                Section("Дефолтные настройки") {
                    NavigationLink("Настроить дефолты") {
                        DefaultAnswersView(settings: $settings)
                    }
                }
            }
            .navigationTitle("Настройки")
        }
    }
    
    private func saveSettings() {
        var components = DateComponents()
        components.hour = notificationHour
        components.minute = notificationMinute
        settings.notificationTime = components
        StorageService.shared.saveSettings(settings)
    }
}

struct DefaultAnswersView: View {
    @Binding var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section("Дефолтные ответы") {
                Picker("Отношение", selection: $settings.defaultAnswers.relationship) {
                    ForEach(Relationship.allCases, id: \.self) { relationship in
                        Text(relationship.displayName).tag(relationship)
                    }
                }
                
                Picker("Обращение", selection: $settings.defaultAnswers.addressing) {
                    ForEach(Addressing.allCases, id: \.self) { addressing in
                        Text(addressing.displayName).tag(addressing)
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("Уровень юмора: \(settings.defaultAnswers.humorLevel)")
                    Slider(
                        value: Binding(
                            get: { Double(settings.defaultAnswers.humorLevel) },
                            set: { settings.defaultAnswers.humorLevel = Int($0) }
                        ),
                        in: 0...3,
                        step: 1
                    )
                }
                
                Picker("Вектор", selection: $settings.defaultAnswers.vector) {
                    ForEach(Vector.allCases, id: \.self) { vector in
                        Text(vector.displayName).tag(vector)
                    }
                }
                
                Picker("Длина", selection: $settings.defaultAnswers.length) {
                    ForEach(Length.allCases, id: \.self) { length in
                        Text(length.displayName).tag(length)
                    }
                }
            }
        }
        .navigationTitle("Дефолты")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Готово") {
                    StorageService.shared.saveSettings(settings)
                    dismiss()
                }
            }
        }
    }
}

