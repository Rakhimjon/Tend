//
//  HabitRepositoryTests.swift
//  TendTests
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Daily goals, toggles, rest days and CSV against an in-memory store.
//

import Foundation
import Testing
@testable import Tend

struct HabitRepositoryTests {
    private let day = Calendar.current.startOfDay(for: .now)

    @Test func incrementCountsUpToGoalThenStartsOver() {
        let container = AppContainer(inMemory: true)
        let habit = Habit(name: "Water", target: 3, unit: "glasses")
        container.repository.insert(habit)

        container.repository.increment(habit, on: day)
        container.repository.increment(habit, on: day)
        #expect(habit.count(on: day) == 2)
        #expect(!habit.doneDays.contains(day))
        #expect(habit.goalLabel(count: 2) == "2/3 glasses")

        container.repository.increment(habit, on: day)
        #expect(habit.doneDays.contains(day))

        container.repository.increment(habit, on: day)
        #expect(habit.count(on: day) == 0)
    }

    @Test func toggleCompletesWholeGoalAndUndoes() {
        let container = AppContainer(inMemory: true)
        let habit = Habit(name: "Water", target: 8)
        container.repository.insert(habit)

        container.repository.toggle(habit, on: day)
        #expect(habit.count(on: day) == 8)
        container.repository.toggle(habit, on: day)
        #expect(habit.count(on: day) == 0)
    }

    @Test func simpleHabitIncrementIsAToggle() {
        let container = AppContainer(inMemory: true)
        let habit = Habit(name: "Read")
        container.repository.insert(habit)

        container.repository.increment(habit, on: day)
        #expect(habit.doneDays == [day])
        container.repository.increment(habit, on: day)
        #expect(habit.doneDays.isEmpty)
    }

    @Test func restDayToggles() {
        let container = AppContainer(inMemory: true)
        container.repository.toggleRest(on: day)
        #expect(container.repository.restDays() == [day])
        container.repository.toggleRest(on: day)
        #expect(container.repository.restDays().isEmpty)
    }

    @Test func csvEscapesQuotesAndHasCounts() {
        let container = AppContainer(inMemory: true)
        let habit = Habit(name: "Say \"hi\"")
        container.repository.insert(habit)
        container.repository.increment(habit, on: day)

        let lines = container.repository.checkInsCSV().split(separator: "\n")
        #expect(lines.first == "date,habit,count")
        #expect(lines.last?.hasSuffix(",\"Say \"\"hi\"\"\",1") == true)
    }
}
