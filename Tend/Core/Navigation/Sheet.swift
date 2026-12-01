//
//  Sheet.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Screens presented modally.
//

import Foundation

enum Sheet: Identifiable {
    case newHabit
    case editHabit(Habit)

    var id: String {
        switch self {
        case .newHabit: "new"
        case .editHabit(let habit): "edit-\(habit.id)"
        }
    }
}
