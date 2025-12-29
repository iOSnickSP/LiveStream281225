//
//  ContentView.swift
//  LiveStream281225
//
//  Created by Сергей Вихляев on 28.12.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var showOnboarding = false
    @State private var hasCheckedOnboarding = false
    
    var body: some View {
        Group {
            if hasCheckedOnboarding {
                if showOnboarding {
                    OnboardingView(isPresented: $showOnboarding)
                } else {
                    MainTabView()
                }
            } else {
                ProgressView()
                    .onAppear {
                        checkOnboardingStatus()
                    }
            }
        }
    }
    
    private func checkOnboardingStatus() {
        let settings = StorageService.shared.loadSettings()
        showOnboarding = !settings.hasCompletedOnboarding
        hasCheckedOnboarding = true
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
                .tag(0)
            
            SettingsView()
                .tabItem {
                    Label("Настройки", systemImage: "gearshape.fill")
                }
                .tag(1)
        }
    }
}

#Preview {
    ContentView()
}
