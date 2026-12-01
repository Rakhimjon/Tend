//
//  CalendarViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Month of all habits: daily progress, rest days (also planned ahead), and check-ins for any past day.
//

import Foundation
import Observation

@Observable
final class CalendarViewModel {
    private(set) var month: Date
    private(set) var selectedDay: Date
    private(set) var progress: [Date: Double] = [:]
    private(set) var restDays: Set<Date> = []
    private(set) var rows: [CalendarModel.Row] = []

    private let repository: HabitRepository
    private let stats: HabitStatsService
    private let router: any Routing
    private let calendar = Calendar.current

    init(repository: HabitRepository, stats: HabitStatsService, router: any Routing) {
        self.repository = repository
        self.stats = stats
        self.router = router
        let today = Calendar.current.startOfDay(for: .now)
        selectedDay = today
        month = Calendar.current.dateInterval(of: .month, for: today)?.start ?? today
    }

    var revision: Int { repository.revision }
    var today: Date { calendar.startOfDay(for: .now) }
    var isCurrentMonth: Bool { calendar.isDate(month, equalTo: today, toGranularity: .month) }
    /// Future days can be planned (rest days) but not checked off.
    var canCheckIn: Bool { selectedDay <= today }
    var isRestDay: Bool { restDays.contains(selectedDay) }
    var doneCount: Int { rows.filter(\.isDone).count }

    func load() {
        let habits = repository.habits().filter { !$0.isArchived }
        restDays = repository.restDays()

        var map: [Date: Double] = [:]
        var day = month
        while calendar.isDate(day, equalTo: month, toGranularity: .month), day <= today {
            let due = habits.filter {
                stats.isDue(day, weekdays: Set($0.weekdays), since: $0.createdAt, rest: restDays) || $0.doneDays.contains(day)
            }
            if !due.isEmpty {
                map[day] = Double(due.filter { $0.doneDays.contains(day) }.count) / Double(due.count)
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        progress = map

        rows = habits
            .filter { stats.isScheduled(selectedDay, weekdays: Set($0.weekdays)) }
            .map { CalendarModel.Row(habit: $0, isDone: $0.doneDays.contains(selectedDay)) }
    }

    func didTapPreviousMonth() { moveMonth(by: -1) }
    func didTapNextMonth() { moveMonth(by: 1) }

    func didSelect(_ day: Date) {
        selectedDay = day
        load()
    }

    func didToggle(_ row: CalendarModel.Row) {
        guard canCheckIn else { return }
        repository.toggle(row.habit, on: selectedDay)
    }

    func didToggleRest() {
        repository.toggleRest(on: selectedDay)
    }

    func didTapToday() {
        month = calendar.dateInterval(of: .month, for: today)?.start ?? today
        selectedDay = today
        load()
    }

    func didTapHabit(_ habit: Habit) {
        router.push(.habitDetail(habit))
    }

    private func moveMonth(by value: Int) {
        guard let next = calendar.date(byAdding: .month, value: value, to: month) else { return }
        month = next
        load()
    }
}
