//
//  HabitsViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Lists every habit with its strength and streak.
//

import Foundation
import Observation

@Observable
final class HabitsViewModel {
    private(set) var rows: [HabitsModel.Row] = []
    private(set) var archived: [HabitsModel.Row] = []

    private let repository: HabitRepository
    private let stats: HabitStatsService
    private let router: any Routing

    init(repository: HabitRepository, stats: HabitStatsService, router: any Routing) {
        self.repository = repository
        self.stats = stats
        self.router = router
    }

    var revision: Int { repository.revision }

    func load() {
        let rest = repository.restDays()
        let all = repository.habits().map { habit in
            let done = habit.doneDays
            let weekdays = Set(habit.weekdays)
            return HabitsModel.Row(
                habit: habit,
                strength: stats.strength(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt),
                streak: stats.streak(done: done, weekdays: weekdays, rest: rest, since: habit.createdAt)
            )
        }
        rows = all.filter { !$0.habit.isArchived }
        archived = all.filter(\.habit.isArchived)
    }

    func didTapHabit(_ habit: Habit) {
        router.push(.habitDetail(habit))
    }

    func didTapAdd() {
        router.present(.newHabit)
    }
}
