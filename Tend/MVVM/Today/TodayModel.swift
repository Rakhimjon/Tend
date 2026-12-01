//
//  TodayModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  View-state for the Today screen.
//

import Foundation
import SwiftData

enum TodayModel {
    struct Row: Identifiable {
        let habit: Habit
        let count: Int
        let streak: HabitStreak

        var id: PersistentIdentifier { habit.persistentModelID }
        var target: Int { max(habit.target, 1) }
        var isDone: Bool { count >= target }
        /// 0…1 fill of the card.
        var fraction: Double { min(Double(count) / Double(target), 1) }
        /// "3/8 glasses" capsule. `nil` for simple habits.
        var goal: String? { habit.goalLabel(count: count) }

        /// `nil` when the goal capsule already says enough.
        var subtitle: String? {
            if streak.atRisk, !isDone { return String(localized: "Never miss twice. The tiny version counts.") }
            if !habit.tinyVersion.isEmpty { return habit.tinyVersion }
            if !habit.cue.isEmpty { return habit.intention }
            return goal == nil ? String(localized: "Start today") : nil
        }
    }

    struct Day: Identifiable {
        let date: Date
        /// `nil` when nothing was due that day.
        let progress: Double?
        let isFuture: Bool

        var id: Date { date }
    }
}
