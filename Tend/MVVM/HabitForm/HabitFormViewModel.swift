//
//  HabitFormViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Draft state for creating or editing a habit.
//

import Foundation
import Observation

@Observable
final class HabitFormViewModel {
    var name: String
    var tinyVersion: String
    var cue: String
    var weekdays: Set<Int>
    var target: Int
    var unit: String
    var symbol: String
    var color: HabitColor
    var remindersOn: Bool
    var reminderTime: Date

    private let habit: Habit?
    private let repository: HabitRepository
    private let router: any Routing

    init(habit: Habit?, repository: HabitRepository, router: any Routing) {
        self.habit = habit
        self.repository = repository
        self.router = router
        name = habit?.name ?? ""
        tinyVersion = habit?.tinyVersion ?? ""
        cue = habit?.cue ?? ""
        weekdays = Set(habit?.weekdays ?? Array(1...7))
        target = habit?.target ?? 1
        unit = habit?.unit ?? ""
        symbol = habit?.symbol ?? HabitFormModel.symbols[0].name
        color = habit?.color ?? .blue
        remindersOn = habit?.reminder != nil
        reminderTime = habit?.reminder
            ?? Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: .now)
            ?? .now
    }

    var isEditing: Bool { habit != nil }
    var canSave: Bool { !trimmed(name).isEmpty && !weekdays.isEmpty }
    var weekdayOrder: [Int] { HabitFormModel.orderedWeekdays() }

    func weekdaySymbol(_ weekday: Int) -> String {
        Calendar.current.veryShortStandaloneWeekdaySymbols[weekday - 1]
    }

    func didToggle(weekday: Int) {
        if weekdays.contains(weekday) { weekdays.remove(weekday) } else { weekdays.insert(weekday) }
    }

    func didEnableReminders() async {
        if !(await repository.requestReminderPermission()) { remindersOn = false }
    }

    func didTapSave() {
        let target = habit ?? Habit(name: "")
        target.name = trimmed(name)
        target.tinyVersion = trimmed(tinyVersion)
        target.cue = trimmed(cue)
        target.weekdays = weekdays.sorted()
        target.target = self.target
        target.unit = self.target > 1 ? trimmed(unit) : ""
        target.symbol = symbol
        target.color = color
        target.reminder = remindersOn ? reminderTime : nil
        if habit == nil { repository.insert(target) } else { repository.update(target) }
        router.dismissSheet()
    }

    func didTapCancel() {
        router.dismissSheet()
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
