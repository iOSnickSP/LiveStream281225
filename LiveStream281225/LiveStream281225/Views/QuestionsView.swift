//
//  QuestionsView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct QuestionsView: View {
    let contact: ContactCandidate
    @StateObject private var viewModel: QuestionsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResult = false
    
    init(contact: ContactCandidate) {
        self.contact = contact
        _viewModel = StateObject(wrappedValue: QuestionsViewModel(contact: contact))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text(contact.displayName)
                        .font(.title2)
                        .bold()
                        .padding(.top)
                    
                    questionSection(
                        title: "Кто человек для меня",
                        options: Relationship.allCases,
                        selected: viewModel.answers.relationship,
                        selection: { viewModel.answers.relationship = $0 }
                    )
                    
                    questionSection(
                        title: "Обращение",
                        options: Addressing.allCases,
                        selected: viewModel.answers.addressing,
                        selection: { viewModel.answers.addressing = $0 }
                    )
                    
                    humorLevelSection
                    
                    questionSection(
                        title: "Вектор",
                        options: Vector.allCases,
                        selected: viewModel.answers.vector,
                        selection: { viewModel.answers.vector = $0 }
                    )
                    
                    questionSection(
                        title: "Длина",
                        options: Length.allCases,
                        selected: viewModel.answers.length,
                        selection: { viewModel.answers.length = $0 }
                    )
                    
                    personalTouchSection
                    
                    boundariesSection
                    
                    Button {
                        Task {
                            await viewModel.generate()
                            if !viewModel.generatedTexts.isEmpty {
                                showResult = true
                            }
                        }
                    } label: {
                        if viewModel.isGenerating {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Label("Сгенерировать", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isGenerating)
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                .padding()
            }
            .navigationTitle("Вопросы")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showResult) {
                if !viewModel.generatedTexts.isEmpty {
                    ResultView(
                        texts: viewModel.generatedTexts,
                        selectedIndex: $viewModel.selectedTextIndex,
                        contact: contact,
                        viewModel: viewModel
                    )
                }
            }
            .onChange(of: viewModel.generatedTexts) { oldValue, newValue in
                if !newValue.isEmpty {
                    showResult = true
                }
            }
        }
    }
    
    private func questionSection<T: Hashable & RawRepresentable>(
        title: String,
        options: [T],
        selected: T,
        selection: @escaping (T) -> Void
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Button {
                        selection(option)
                    } label: {
                        Text(option.rawValue)
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 10)
                            .background(selected == option ? Color.blue : Color(.systemGray5))
                            .foregroundColor(selected == option ? .white : .primary)
                            .cornerRadius(8)
                    }
                }
            }
        }
    }
    
    private var humorLevelSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Уровень юмора")
                .font(.headline)
            
            HStack(spacing: 8) {
                humorLevelButton(title: "0", level: 0)
                humorLevelButton(title: "1-2", level: 1)
                humorLevelButton(title: "3", level: 3, subtitle: "жесть")
            }
        }
    }
    
    private func humorLevelButton(title: String, level: Int, subtitle: String? = nil) -> some View {
        Button {
            // Если выбрали "1-2", устанавливаем 1 (средний уровень)
            // Если выбрали "3", устанавливаем 3 (жесть)
            // Если выбрали "0", устанавливаем 0
            viewModel.answers.humorLevel = level
        } label: {
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption2)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 60)
            .padding(.vertical, 12)
            .background(isHumorLevelSelected(level) ? Color.blue : Color(.systemGray5))
            .foregroundColor(isHumorLevelSelected(level) ? .white : .primary)
            .cornerRadius(8)
        }
    }
    
    private func isHumorLevelSelected(_ level: Int) -> Bool {
        let currentLevel = viewModel.answers.humorLevel
        // Для уровня 1-2: если текущий уровень 1 или 2, показываем как выбранный
        if level == 1 {
            return currentLevel == 1 || currentLevel == 2
        }
        return currentLevel == level
    }
    
    private var personalTouchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Что личного затронуть?")
                .font(.headline)
            
            TextField("Например: хобби-хорсинг", text: $viewModel.answers.personalTouch)
                .textFieldStyle(.roundedBorder)
        }
    }
    
    private var boundariesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ограничения/границы (опционально)")
                .font(.headline)
            
            TextField("Например: не упоминать работу", text: $viewModel.answers.boundaries)
                .textFieldStyle(.roundedBorder)
        }
    }
}

