//
//  HabitStreak.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Streak under the never-miss-twice rule.
//

import Foundation

struct HabitStreak: Equatable {
    /// Scheduled days kept; one isolated miss does not reset it.
    let count: Int
    /// Last scheduled day was missed and today is still open: missing again ends the streak.
    let atRisk: Bool
}
