//
//  Completion.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  One check-in for a habit on one day.
//

import Foundation
import SwiftData

@Model
final class Completion {
    /// Start of the local day.
    var day: Date
    /// Progress toward the habit's daily `target`.
    var count = 1
    var habit: Habit?

    init(day: Date, count: Int = 1) {
        self.day = day
        self.count = count
    }
}
