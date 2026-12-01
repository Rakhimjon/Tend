//
//  RootView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Splash on every launch, onboarding once, then the tabs. Applies the chosen theme.
//

import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var showSplash = true
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @AppStorage(AppTheme.storageKey) private var theme = AppTheme.system

    var body: some View {
        ZStack {
            if showSplash {
                container.makeSplashView {
                    withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)
            } else if hasOnboarded {
                MainTabView(container: container)
            } else {
                container.makeOnboardingView { hasOnboarded = true }
            }
        }
        .preferredColorScheme(theme.colorScheme)
    }
}

#Preview {
    RootView(container: AppContainer(inMemory: true))
}
