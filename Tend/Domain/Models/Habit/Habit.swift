//
//  Habit.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  A habit the user is building, with its cue, tiny version and schedule.
//

import Foundation
import SwiftData

@Model
final class Habit {
    var id = UUID()
    var name: String
    /// Two-minute version of the habit (start tiny).
    var tinyVersion: String
    /// Existing routine the habit follows: "After I <cue>".
    var cue: String
    var symbol: String
    var colorRaw: String
    /// `Calendar` weekday numbers, 1 = Sunday … 7 = Saturday.
    var weekdays: [Int]
    /// Only hour and minute are used. `nil` = no reminder.
    var reminder: Date?
    var createdAt: Date
    var sortOrder: Int
    /// Archived habits keep their history but leave Today, Calendar and reminders.
    var isArchived = false
    /// Daily goal, e.g. 8 (glasses). 1 = simple done / not done.
    var target = 1
    /// Unit for the goal, e.g. "glasses". Empty for simple habits.
    var unit = ""
    @Relationship(deleteRule: .cascade, inverse: \Completion.habit)
    var completions: [Completion] = []

    init(
        name: String,
        tinyVersion: String = "",
        cue: String = "",
        symbol: String = "checkmark",
        color: HabitColor = .blue,
        weekdays: [Int] = Array(1...7),
        target: Int = 1,
        unit: String = "",
        reminder: Date? = nil,
        createdAt: Date = .now,
        sortOrder: Int = 0
    ) {
        self.name = name
        self.tinyVersion = tinyVersion
        self.cue = cue
        self.symbol = symbol
        self.colorRaw = color.rawValue
        self.weekdays = weekdays
        self.target = target
        self.unit = unit
        self.reminder = reminder
        self.createdAt = createdAt
        self.sortOrder = sortOrder
    }

    var color: HabitColor {
        get { HabitColor(rawValue: colorRaw) ?? .blue }
        set { colorRaw = newValue.rawValue }
    }

    /// Days the daily goal was reached.
    var doneDays: Set<Date> { Set(completions.filter { $0.count >= max(target, 1) }.map(\.day)) }

    /// Progress toward the goal on `day` (start of day).
    func count(on day: Date) -> Int {
        completions.first { $0.day == day }?.count ?? 0
    }

    /// "3/8 glasses". `nil` for simple habits.
    func goalLabel(count: Int) -> String? {
        guard target > 1 else { return nil }
        return unit.isEmpty ? "\(count)/\(target)" : "\(count)/\(target) \(unit)"
    }

    /// Implementation intention: "After I pour my coffee, I will read one page."
    var intention: String {
        let action = tinyVersion.isEmpty ? name : tinyVersion
        guard !cue.isEmpty else { return action }
        // Mid-sentence: "I will read one page", not "I will Read one page".
        let midSentence = action.prefix(1).lowercased() + action.dropFirst()
        return String(localized: "After I \(cue), I will \(midSentence).")
    }
}
