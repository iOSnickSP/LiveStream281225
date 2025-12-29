//
//  OnboardingView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            if viewModel.currentStep == 0 {
                welcomeStep
            } else if viewModel.currentStep == 1 {
                contactsPermissionStep
            } else if viewModel.currentStep == 2 {
                notificationsPermissionStep
            } else if viewModel.currentStep == 3 {
                googlePermissionStep
            } else {
                completionStep
            }
        }
        .padding()
    }
    
    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "gift.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Добро пожаловать!")
                .font(.largeTitle)
                .bold()
            
            Text("Я помогу тебе создавать персональные поздравления с днём рождения. В день ДР задам 5 вопросов и сгенерирую уникальный текст.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button("Начать") {
                withAnimation {
                    viewModel.currentStep = 1
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var contactsPermissionStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Доступ к контактам")
                .font(.title)
                .bold()
            
            Text("Нужен доступ к контактам, чтобы найти дни рождения.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                Button("Разрешить") {
                    Task {
                        await viewModel.requestContactsPermission()
                        if viewModel.contactsAuthorized {
                            withAnimation {
                                viewModel.currentStep = 2
                            }
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var notificationsPermissionStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "bell.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Уведомления")
                .font(.title)
                .bold()
            
            Text("Буду напоминать о приближающихся днях рождения.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                Button("Разрешить") {
                    Task {
                        await viewModel.requestNotificationsPermission()
                        withAnimation {
                            viewModel.currentStep = 3
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var googlePermissionStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Google Calendar")
                .font(.title)
                .bold()
            
            Text("Опционально: можно создавать события в календаре.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                HStack(spacing: 20) {
                    Button("Подключить") {
                        Task {
                            await viewModel.connectGoogle()
                            withAnimation {
                                viewModel.currentStep = 4
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Пропустить") {
                        viewModel.skipGoogle()
                        withAnimation {
                            viewModel.currentStep = 4
                        }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    private var completionStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("Готово!")
                .font(.title)
                .bold()
            
            Button("Начать") {
                viewModel.completeOnboarding()
                isPresented = false
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

