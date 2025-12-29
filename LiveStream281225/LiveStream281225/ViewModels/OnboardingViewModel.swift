//
//  OnboardingViewModel.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var currentStep = 0
    @Published var contactsAuthorized = false
    @Published var notificationsAuthorized = false
    @Published var googleConnected = false
    @Published var isLoading = false
    
    private let contactsService = ContactsService.shared
    private let storageService = StorageService.shared
    
    func requestContactsPermission() async {
        isLoading = true
        contactsAuthorized = await contactsService.requestAuthorization()
        isLoading = false
    }
    
    func requestNotificationsPermission() async {
        isLoading = true
        notificationsAuthorized = await NotificationService.shared.requestAuthorization()
        isLoading = false
    }
    
    func connectGoogle() async {
        isLoading = true
        do {
            try await GoogleCalendarService.shared.authenticate()
            googleConnected = GoogleCalendarService.shared.isAuthenticated()
        } catch {
            googleConnected = false
        }
        isLoading = false
    }
    
    func skipGoogle() {
        googleConnected = false
    }
    
    func completeOnboarding() {
        var settings = storageService.loadSettings()
        settings.hasCompletedOnboarding = true
        storageService.saveSettings(settings)
    }
}

