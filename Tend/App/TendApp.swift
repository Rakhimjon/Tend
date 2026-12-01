//
//  TendApp.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  App entry point. Builds the AppContainer once and shares it with every window.
//

import SwiftUI

@main
struct TendApp: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .tint(.accent)
        }
    }
}
