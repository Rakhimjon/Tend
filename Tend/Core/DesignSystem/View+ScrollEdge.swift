//
//  View+ScrollEdge.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Hard scroll-edge under the floating toolbar so content never shows through buttons (iOS 26+).
//

import SwiftUI

extension View {
    @ViewBuilder
    func hardTopScrollEdge() -> some View {
        if #available(iOS 26, *) {
            scrollEdgeEffectStyle(.hard, for: .top)
        } else {
            self
        }
    }
}
