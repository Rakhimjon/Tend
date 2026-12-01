//
//  HabitStatsServiceTests.swift
//  TendTests
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Never-miss-twice streak and habit strength.
//

import Foundation
import Testing
@testable import Tend

struct HabitStatsServiceTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
    private var service: HabitStatsService { HabitStatsService(calendar: calendar) }
    private let everyDay = Set(1...7)
    /// Wednesday 10 Jun 2026.
    private var today: Date { calendar.date(from: DateComponents(year: 2026, month: 6, day: 10))! }

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: today)!
    }

    @Test func consecutiveDaysCount() {
        let done: Set = [day(-3), day(-2), day(-1)]
        let streak = service.streak(done: done, weekdays: everyDay, since: day(-10), today: today)
        #expect(streak == HabitStreak(count: 3, atRisk: false))
    }

    @Test func todayPendingDoesNotBreakOrRisk() {
        let done: Set = [day(-1)]
        #expect(service.streak(done: done, weekdays: everyDay, since: day(-1), today: today).count == 1)
    }

    @Test func singleMissKeepsStreakAndFlagsRisk() {
        let done: Set = [day(-4), day(-3), day(-2)]
        let streak = service.streak(done: done, weekdays: everyDay, since: day(-4), today: today)
        #expect(streak == HabitStreak(count: 3, atRisk: true))
    }

    @Test func doneTodayClearsRisk() {
        let done: Set = [day(-3), day(-2), day(0)]
        #expect(service.streak(done: done, weekdays: everyDay, since: day(-3), today: today) == HabitStreak(count: 3, atRisk: false))
    }

    @Test func twoMissesInARowEndStreak() {
        let done: Set = [day(-5), day(-4), day(-1)]
        #expect(service.streak(done: done, weekdays: everyDay, since: day(-5), today: today).count == 1)
        #expect(service.streak(done: [day(-5)], weekdays: everyDay, since: day(-5), today: today) == HabitStreak(count: 0, atRisk: false))
    }

    @Test func unscheduledDaysAreIgnored() {
        // Only Mondays (2) and Wednesdays (4). Today is Wednesday; last Monday was day(-2).
        let done: Set = [day(-9), day(-7), day(-2)]
        let streak = service.streak(done: done, weekdays: [2, 4], since: day(-9), today: today)
        #expect(streak.count == 3)
    }

    @Test func strengthRisesAndFades() {
        let all = Set((-30...(-1)).map(day))
        let strong = service.strength(done: all, weekdays: everyDay, since: day(-30), today: today)
        let missed = service.strength(done: all.subtracting([day(-1)]), weekdays: everyDay, since: day(-30), today: today)
        #expect(strong > 0.7 && strong < 1)
        #expect(missed < strong)
        #expect(missed > strong * 0.9)
    }
}

extension HabitStatsServiceTests {
    @Test func restDayIsNotAMiss() {
        // Missed -2 and -1, but -1 is a rest day: one real miss, so the streak holds but is at risk.
        let done: Set = [day(-4), day(-3)]
        let streak = service.streak(done: done, weekdays: everyDay, rest: [day(-1)], since: day(-4), today: today)
        #expect(streak == HabitStreak(count: 2, atRisk: true))
        #expect(service.streak(done: done, weekdays: everyDay, since: day(-4), today: today).count == 0)
    }

    @Test func bestStreakSurvivesLaterBreak() {
        // Run of 4 (with one miss inside), two misses, then 1.
        let done: Set = [day(-10), day(-9), day(-7), day(-6), day(-3)]
        #expect(service.bestStreak(done: done, weekdays: everyDay, since: day(-10), today: today) == 4)
    }

    @Test func recentRateCountsDueDaysOnly() {
        let done: Set = [day(-3), day(-1)]
        let rate = service.recentRate(done: done, weekdays: everyDay, rest: [day(-2)], since: day(-4), today: today)
        #expect(rate == 2.0 / 3.0)
        #expect(service.recentRate(done: [], weekdays: everyDay, since: today, today: today) == nil)
    }
}
