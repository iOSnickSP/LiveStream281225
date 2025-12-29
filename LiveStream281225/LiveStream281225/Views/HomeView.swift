//
//  HomeView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedContact: ContactCandidate?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else {
                        if !viewModel.todayContacts.isEmpty {
                            sectionView(
                                title: "Сегодня",
                                contacts: viewModel.todayContacts,
                                color: .red
                            )
                        }
                        
                        if !viewModel.soonContacts.isEmpty {
                            sectionView(
                                title: "Скоро (7 дней)",
                                contacts: viewModel.soonContacts,
                                color: .orange
                            )
                        }
                        
                        if !viewModel.nextContacts.isEmpty {
                            sectionView(
                                title: "Ближайшие (30 дней)",
                                contacts: viewModel.nextContacts,
                                color: .blue
                            )
                        }
                        
                        if viewModel.todayContacts.isEmpty &&
                           viewModel.soonContacts.isEmpty &&
                           viewModel.nextContacts.isEmpty {
                            emptyStateView
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Дни рождения")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            await viewModel.refresh()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .sheet(item: $selectedContact) { contact in
                ContactDetailView(contact: contact)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenContactGeneration"))) { notification in
                if let contactId = notification.userInfo?["contactId"] as? String {
                    // Ищем контакт во всех списках
                    let allContacts = viewModel.todayContacts + viewModel.soonContacts + viewModel.nextContacts
                    if let contact = allContacts.first(where: { $0.contactId == contactId }) {
                        selectedContact = contact
                    } else {
                        // Если не нашли, перезагружаем контакты
                        Task {
                            await viewModel.refresh()
                            // Повторяем поиск после обновления
                            let updatedContacts = viewModel.todayContacts + viewModel.soonContacts + viewModel.nextContacts
                            if let contact = updatedContacts.first(where: { $0.contactId == contactId }) {
                                selectedContact = contact
                            }
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenContactGeneration"))) { notification in
                if let contactId = notification.userInfo?["contactId"] as? String {
                    if let contact = viewModel.todayContacts.first(where: { $0.contactId == contactId }) ??
                                     viewModel.soonContacts.first(where: { $0.contactId == contactId }) ??
                                     viewModel.nextContacts.first(where: { $0.contactId == contactId }) {
                        selectedContact = contact
                    }
                }
            }
        }
    }
    
    private func sectionView(title: String, contacts: [ContactCandidate], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(color)
            
            ForEach(contacts) { contact in
                ContactRowView(contact: contact) {
                    selectedContact = contact
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("Нет дней рождения")
                .font(.title2)
                .bold()
            
            Text("Добавьте дни рождения в контакты")
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct ContactRowView: View {
    let contact: ContactCandidate
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(contact.displayName)
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    if let daysUntil = contact.daysUntilBirthday {
                        if daysUntil == 0 {
                            Text("Сегодня!")
                                .font(.caption)
                                .foregroundColor(.red)
                        } else {
                            Text("Через \(daysUntil) дн.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

