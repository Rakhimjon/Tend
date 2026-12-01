//
//  TodayViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Builds the 7-day strip (ends today, never shows future days) and the day's habit cards.
//

import Foundation
import Observation

@Observable
final class TodayViewModel {
    private(set) var week: [TodayModel.Day] = []
    private(set) var scheduled: [TodayModel.Row] = []
    private(set) var others: [Habit] = []
    private(set) var selectedDay: Date
    private(set) var isRestDay = false
    var isPickingDate = false

    private let repository: HabitRepository
    private let stats: HabitStatsService
    private let router: any Routing
    private let calendar = Calendar.current

    init(repository: HabitRepository, stats: HabitStatsService, router: any Routing) {
        self.repository = repository
        self.stats = stats
        self.router = router
        selectedDay = calendar.startOfDay(for: .now)
    }

    var revision: Int { repository.revision }
    var today: Date { calendar.startOfDay(for: .now) }
    var hasHabits: Bool { !scheduled.isEmpty || !others.isEmpty }
    var doneCount: Int { scheduled.filter(\.isDone).count }
    var progress: Double { scheduled.isEmpty ? 0 : Double(doneCount) / Double(scheduled.count) }
    var isToday: Bool { selectedDay == today }

    var message: String {
        if isRestDay { return String(localized: "Rest day. Nothing you skip today counts as a miss.") }
        if scheduled.isEmpty { return String(localized: "Nothing planned. Rest is part of it.") }
        let left = scheduled.count - doneCount
        if left == 0 { return String(localized: "All done. You're becoming who you want to be.") }
        return String(localized: "\(left) left. Small steps still count.")
    }

    func load() {
        let habits = repository.habits().filter { !$0.isArchived }
        let rest = repository.restDays()
        if selectedDay > today { selectedDay = today }
        isRestDay = rest.contains(selectedDay)

        scheduled = habits
            .filter { stats.isScheduled(selectedDay, weekdays: Set($0.weekdays)) }
            .map { habit in
                TodayModel.Row(
                    habit: habit,
                    count: habit.count(on: selectedDay),
                    streak: stats.streak(done: habit.doneDays, weekdays: Set(habit.weekdays), rest: rest, since: habit.createdAt, today: today)
                )
            }
        others = habits.filter { !stats.isScheduled(selectedDay, weekdays: Set($0.weekdays)) }
        week = makeWeek(habits: habits, rest: rest)
    }

    func didSelect(_ day: TodayModel.Day) {
        select(day.date)
    }

    /// Swipe the strip: -1 = the 7 days before, +1 = back toward today. Never past today.
    func didSwipeWeek(by weeks: Int) {
        guard let day = calendar.date(byAdding: .weekOfYear, value: weeks, to: selectedDay) else { return }
        select(min(day, today))
    }

    func didTapCalendar() {
        isPickingDate = true
    }

    func didPick(_ date: Date) {
        isPickingDate = false
        select(date)
    }

    func didTapToday() {
        select(today)
    }

    /// Card button: one step toward the goal (a toggle for simple habits).
    func didTapCheck(_ row: TodayModel.Row) {
        repository.increment(row.habit, on: selectedDay)
    }

    func didTapMarkDone(_ row: TodayModel.Row) {
        repository.toggle(row.habit, on: selectedDay)
    }

    func didTapReset(_ row: TodayModel.Row) {
        repository.reset(row.habit, on: selectedDay)
    }

    func didTapHabit(_ habit: Habit) {
        router.push(.habitDetail(habit))
    }

    func didTapAdd() {
        router.present(.newHabit)
    }

    private func select(_ date: Date) {
        selectedDay = min(calendar.startOfDay(for: date), today)
        load()
    }

    /// Seven days ending today, or the earlier 7-day block that holds the selected day.
    /// Future days are never shown: they can't be checked off, and planning lives in the Calendar tab.
    private func makeWeek(habits: [Habit], rest: Set<Date>) -> [TodayModel.Day] {
        let daysBack = calendar.dateComponents([.day], from: selectedDay, to: today).day ?? 0
        guard let end = calendar.date(byAdding: .day, value: -(daysBack / 7) * 7, to: today) else { return [] }
        return (-6...0).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: end) else { return nil }
            let due = habits.filter {
                stats.isDue(date, weekdays: Set($0.weekdays), since: $0.createdAt, rest: rest) || $0.doneDays.contains(date)
            }
            let done = due.filter { $0.doneDays.contains(date) }.count
            return TodayModel.Day(
                date: date,
                progress: due.isEmpty ? nil : Double(done) / Double(due.count)
            )
        }
    }
}
