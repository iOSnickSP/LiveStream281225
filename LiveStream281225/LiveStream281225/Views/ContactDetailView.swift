//
//  ContactDetailView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct ContactDetailView: View {
    let contact: ContactCandidate
    @Environment(\.dismiss) private var dismiss
    @State private var showQuestions = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Text(contact.displayName)
                            .font(.largeTitle)
                            .bold()
                        
                        if let daysUntil = contact.daysUntilBirthday {
                            if daysUntil == 0 {
                                Label("Сегодня день рождения!", systemImage: "gift.fill")
                                    .foregroundColor(.red)
                            } else {
                                Text("Через \(daysUntil) дн.")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    
                    if canGenerate {
                        Button {
                            showQuestions = true
                        } label: {
                            Label("Сгенерировать поздравление", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    } else {
                        VStack(spacing: 8) {
                            Text("Генерация будет доступна за 3 дня до дня рождения")
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            if let daysUntil = contact.daysUntilBirthday, daysUntil > 3 {
                                Text("Осталось \(daysUntil) дн.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                    }
                }
                .padding()
            }
            .navigationTitle("Именинник")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showQuestions) {
                QuestionsView(contact: contact)
            }
        }
    }
    
    private var canGenerate: Bool {
        guard let daysUntil = contact.daysUntilBirthday else { return false }
        
        // Разрешаем генерацию за 3 дня до ДР и до конца дня рождения (включительно)
        // daysUntil == 0 означает сегодня (день ДР)
        // daysUntil < 0 означает что ДР уже прошел сегодня (но еще в пределах дня)
        // daysUntil от 1 до 3 означает за 1-3 дня до ДР
        
        if daysUntil <= 0 {
            // Сегодня ДР или ДР уже прошел сегодня (но еще в пределах дня)
            return true
        }
        
        // Разрешаем за 3 дня до ДР
        if daysUntil <= 3 {
            return true
        }
        
        return false
    }
}

