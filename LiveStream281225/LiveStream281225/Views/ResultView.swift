//
//  ResultView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct ResultView: View {
    let texts: [String]
    @Binding var selectedIndex: Int
    let contact: ContactCandidate
    let viewModel: QuestionsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showShareSheet = false
    @State private var isRegenerating = false
    
    var currentText: String {
        guard selectedIndex < texts.count else { return texts.first ?? "" }
        return texts[selectedIndex]
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Селектор вариантов
                    if texts.count > 1 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Вариант \(selectedIndex + 1) из \(texts.count)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(0..<texts.count, id: \.self) { index in
                                        Button {
                                            selectedIndex = index
                                        } label: {
                                            Text("\(index + 1)")
                                                .font(.subheadline)
                                                .frame(width: 40, height: 40)
                                                .background(selectedIndex == index ? Color.blue : Color(.systemGray5))
                                                .foregroundColor(selectedIndex == index ? .white : .primary)
                                                .cornerRadius(8)
                                        }
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                    }
                    
                    // Текст поздравления
                    Text(currentText)
                        .textSelection(.enabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    
                    // Кнопки действий
                    HStack(spacing: 12) {
                        Button {
                            UIPasteboard.general.string = currentText
                        } label: {
                            Label("Копировать", systemImage: "doc.on.doc")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        
                        Button {
                            showShareSheet = true
                        } label: {
                            Label("Поделиться", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    
                    // Кнопка повторной генерации
                    Button {
                        Task {
                            isRegenerating = true
                            await viewModel.generate()
                            isRegenerating = false
                            selectedIndex = 0
                        }
                    } label: {
                        if isRegenerating {
                            HStack {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                Text("Генерирую...")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        } else {
                            Label("Сгенерировать заново", systemImage: "arrow.clockwise")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .disabled(isRegenerating)
                }
                .padding()
            }
            .navigationTitle("Результат")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [currentText])
            }
            .onChange(of: viewModel.generatedTexts) { oldValue, newValue in
                if !newValue.isEmpty && selectedIndex >= newValue.count {
                    selectedIndex = 0
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

