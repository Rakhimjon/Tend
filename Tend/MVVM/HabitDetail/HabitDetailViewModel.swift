//
//  HabitDetailViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Streaks, strength, 66-day progress, month calendar and history for one habit.
//

import Foundation
import Observation

@Observable
final class HabitDetailViewModel {
    let habit: Habit
    private(set) var streak = HabitStreak(count: 0, atRisk: false)
    private(set) var bestStreak = 0
    private(set) var strength = 0.0
    private(set) var recentRate: Double?
    private(set) var checkIns = 0
    private(set) var weeks: [HabitDetailModel.Week] = []
    private(set) var month: Date
    var isConfirmingDelete = false

    private var done: Set<Date> = []
    private var rest: Set<Date> = []
    private let repository: HabitRepository
    private let stats: HabitStatsService
    private let router: any Routing
    private let calendar = Calendar.current

    init(habit: Habit, repository: HabitRepository, stats: HabitStatsService, router: any Routing) {
        self.habit = habit
        self.repository = repository
        self.stats = stats
        self.router = router
        let today = Calendar.current.startOfDay(for: .now)
        month = Calendar.current.dateInterval(of: .month, for: today)?.start ?? today
    }

    var revision: Int { repository.revision }
    var formationProgress: Double { min(Double(checkIns) / Double(HabitStatsService.formationDays), 1) }
    var formationDays: Int { HabitStatsService.formationDays }
    var today: Date { calendar.startOfDay(for: .now) }
    var isCurrentMonth: Bool { calendar.isDate(month, equalTo: today, toGranularity: .month) }

    func load() {
        guard !habit.isDeleted, habit.modelContext != nil else { return }
        done = habit.doneDays
        rest = repository.restDays()
        let weekdays = Set(habit.weekdays)
        streak = stats.streak(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt)
        bestStreak = stats.bestStreak(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt)
        strength = stats.strength(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt)
        recentRate = stats.recentRate(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt)
        checkIns = done.count
        weeks = makeWeeks()
    }

    func state(for day: Date) -> HabitDetailModel.CellState {
        if done.contains(day) { return .done }
        if rest.contains(day) { return .rest }
        if day > today {
            return !habit.isArchived && stats.isDue(day, weekdays: Set(habit.weekdays), since: habit.createdAt) ? .planned : .future
        }
        if day == today { return .future }
        if stats.isDue(day, weekdays: Set(habit.weekdays), since: habit.createdAt) { return .missed }
        return .off
    }

    /// Log or undo a past day, e.g. a check-in forgotten yesterday.
    func didTapDay(_ day: Date) {
        guard day <= today else { return }
        repository.toggle(habit, on: day)
    }

    func didTapPreviousMonth() { moveMonth(by: -1) }
    func didTapNextMonth() { moveMonth(by: 1) }

    func didTapToday() {
        month = calendar.dateInterval(of: .month, for: today)?.start ?? today
    }

    func didTapEdit() {
        router.present(.editHabit(habit))
    }

    func didTapArchive() {
        repository.setArchived(habit, !habit.isArchived)
    }

    func didTapDelete() {
        isConfirmingDelete = true
    }

    func didConfirmDelete() {
        router.pop()
        repository.delete(habit)
    }

    private func moveMonth(by value: Int) {
        guard let next = calendar.date(byAdding: .month, value: value, to: month) else { return }
        month = next
    }

    private func makeWeeks() -> [HabitDetailModel.Week] {
        guard
            let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start,
            let firstWeek = calendar.date(byAdding: .weekOfYear, value: -(HabitDetailModel.historyWeeks - 1), to: thisWeek)
        else { return [] }

        return (0..<HabitDetailModel.historyWeeks).compactMap { week in
            guard let start = calendar.date(byAdding: .weekOfYear, value: week, to: firstWeek) else { return nil }
            let cells = (0..<7).compactMap { offset -> HabitDetailModel.Cell? in
                guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
                return HabitDetailModel.Cell(day: day, state: state(for: day))
            }
            return HabitDetailModel.Week(cells: cells)
        }
    }
}
