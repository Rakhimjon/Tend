//
//  HabitsModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  View-state for the Habits list.
//

import Foundation
import SwiftData

enum HabitsModel {
    struct Row: Identifiable {
        let habit: Habit
        let strength: Double
        let streak: HabitStreak

        var id: PersistentIdentifier { habit.persistentModelID }
    }
}
