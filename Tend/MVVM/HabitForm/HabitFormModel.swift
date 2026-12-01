//
//  HabitFormModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Static choices for the habit form.
//

import Foundation

enum HabitFormModel {
    struct Symbol: Identifiable {
        let name: String
        let label: LocalizedStringResource

        var id: String { name }
    }

    static let symbols: [Symbol] = [
        Symbol(name: "checkmark", label: "Check"),
        Symbol(name: "book.closed", label: "Reading"),
        Symbol(name: "figure.walk", label: "Walking"),
        Symbol(name: "drop", label: "Water"),
        Symbol(name: "bed.double", label: "Sleep"),
        Symbol(name: "leaf", label: "Nature"),
        Symbol(name: "dumbbell", label: "Workout"),
        Symbol(name: "brain.head.profile", label: "Learning"),
        Symbol(name: "pencil", label: "Writing"),
        Symbol(name: "fork.knife", label: "Food"),
        Symbol(name: "sun.max", label: "Morning"),
        Symbol(name: "moon.stars", label: "Evening"),
        Symbol(name: "heart", label: "Health"),
        Symbol(name: "music.note", label: "Music"),
        Symbol(name: "figure.mind.and.body", label: "Meditation"),
        Symbol(name: "iphone.slash", label: "Less phone"),
    ]

    /// Weekday numbers in the user's locale order (first weekday first).
    static func orderedWeekdays(_ calendar: Calendar = .current) -> [Int] {
        (0..<7).map { (calendar.firstWeekday - 1 + $0) % 7 + 1 }
    }
}
