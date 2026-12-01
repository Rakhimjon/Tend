//
//  OnboardingModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  The four habit principles shown on first launch.
//

import Foundation

enum OnboardingModel {
    struct Page: Identifiable {
        let id: Int
        let symbol: String
        let title: LocalizedStringResource
        let body: LocalizedStringResource
    }

    static let pages: [Page] = [
        Page(id: 0, symbol: "leaf", title: "Start tiny",
             body: "Make it so easy you can't say no. Two minutes is enough to begin."),
        Page(id: 1, symbol: "link", title: "Anchor it",
             body: "Tie each habit to something you already do. \"After I pour my coffee, I will stretch.\""),
        Page(id: 2, symbol: "arrow.uturn.forward", title: "Never miss twice",
             body: "Missing once is human. Your streak survives one miss. Just come back next time."),
        Page(id: 3, symbol: "chart.line.uptrend.xyaxis", title: "Give it time",
             body: "Habits take about 66 days on average to feel automatic. Tend tracks your strength, not perfection."),
    ]
}
