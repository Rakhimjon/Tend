//
//  HabitStatsService.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Pure habit maths: schedule, never-miss-twice streaks, strength, recent rate. Rest days are never misses.
//

import Foundation

struct HabitStatsService {
    /// Lally et al. (2010): median time to automaticity was 66 days.
    static let formationDays = 66
    /// Window for the "last 30 days" rate.
    static let recentWindow = 30
    /// Strength smoothing. 1 - 0.95^66 ≈ 0.97, so strength nears full around day 66.
    private static let alpha = 0.05

    var calendar: Calendar = .current

    func isScheduled(_ day: Date, weekdays: Set<Int>) -> Bool {
        weekdays.contains(calendar.component(.weekday, from: day))
    }

    /// Scheduled, on or after the habit began, and not a rest day.
    func isDue(_ day: Date, weekdays: Set<Int>, since start: Date, rest: Set<Date> = []) -> Bool {
        day >= calendar.startOfDay(for: start) && !rest.contains(day) && isScheduled(day, weekdays: weekdays)
    }

    /// Walks back from today. Two misses in a row end the streak; today and rest days never count as misses.
    func streak(done: Set<Date>, weekdays: Set<Int>, rest: Set<Date> = [], since start: Date, today: Date = .now) -> HabitStreak {
        let todayStart = calendar.startOfDay(for: today)
        var count = 0
        var misses = 0
        var recentMisses = 0
        var sawDone = false

        for day in days(from: first(start, done), through: todayStart).reversed() where isScheduled(day, weekdays: weekdays) {
            if done.contains(day) {
                count += 1
                misses = 0
                sawDone = true
            } else if day != todayStart, !rest.contains(day) {
                misses += 1
                if !sawDone { recentMisses += 1 }
                if misses == 2 { break }
            }
        }
        return HabitStreak(count: count, atRisk: recentMisses == 1 && !done.contains(todayStart))
    }

    /// Longest streak ever, under the same never-miss-twice rule.
    func bestStreak(done: Set<Date>, weekdays: Set<Int>, rest: Set<Date> = [], since start: Date, today: Date = .now) -> Int {
        let todayStart = calendar.startOfDay(for: today)
        var best = 0
        var run = 0
        var misses = 0

        for day in days(from: first(start, done), through: todayStart) where isScheduled(day, weekdays: weekdays) {
            if done.contains(day) {
                run += 1
                misses = 0
                best = max(best, run)
            } else if day != todayStart, !rest.contains(day) {
                misses += 1
                if misses == 2 {
                    run = 0
                    misses = 0
                }
            }
        }
        return best
    }

    /// 0…1. Rises with each scheduled check-in, fades gently on misses. Today is skipped until done.
    func strength(done: Set<Date>, weekdays: Set<Int>, rest: Set<Date> = [], since start: Date, today: Date = .now) -> Double {
        let todayStart = calendar.startOfDay(for: today)
        var value = 0.0
        for day in days(from: first(start, done), through: todayStart) where isScheduled(day, weekdays: weekdays) {
            if done.contains(day) {
                value = value * (1 - Self.alpha) + Self.alpha
            } else if day != todayStart, !rest.contains(day) {
                value *= 1 - Self.alpha
            }
        }
        return value
    }

    /// Share of due days kept in the last `recentWindow` days. `nil` when nothing was due yet.
    func recentRate(done: Set<Date>, weekdays: Set<Int>, rest: Set<Date> = [], since start: Date, today: Date = .now) -> Double? {
        let todayStart = calendar.startOfDay(for: today)
        guard let windowStart = calendar.date(byAdding: .day, value: -(Self.recentWindow - 1), to: todayStart) else { return nil }
        var due = 0
        var kept = 0
        for day in days(from: max(windowStart, first(start, done)), through: todayStart) where isScheduled(day, weekdays: weekdays) {
            if done.contains(day) {
                due += 1
                kept += 1
            } else if day != todayStart, !rest.contains(day) {
                due += 1
            }
        }
        return due == 0 ? nil : Double(kept) / Double(due)
    }

    private func first(_ start: Date, _ done: Set<Date>) -> Date {
        calendar.startOfDay(for: min(start, done.min() ?? start))
    }

    private func days(from start: Date, through end: Date) -> [Date] {
        var result: [Date] = []
        var day = start
        while day <= end {
            result.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return result
    }
}
