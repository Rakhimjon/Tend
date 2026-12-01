//
//  HabitColor.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Muted habit tints. Colour values live in Colors.xcassets.
//

import SwiftUI

enum HabitColor: String, CaseIterable, Identifiable {
    case blue, indigo, teal, sage, plum, rose, sand, slate

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .blue: .habitBlue
        case .indigo: .habitIndigo
        case .teal: .habitTeal
        case .sage: .habitSage
        case .plum: .habitPlum
        case .rose: .habitRose
        case .sand: .habitSand
        case .slate: .habitSlate
        }
    }
}
