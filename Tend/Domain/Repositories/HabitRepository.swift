//
//  HabitRepository.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  What view models use: habit storage plus keeping reminders in sync.
//

import Foundation
import OSLog
import SwiftData

@Observable
final class HabitRepository {
    /// Bumps on every write so screens know to reload.
    private(set) var revision = 0

    /// Held so the context stays valid as long as the repository lives.
    private let container: ModelContainer
    private let context: ModelContext
    private let reminders: ReminderService
    private let calendar = Calendar.current
    private let log = Logger(subsystem: "uz.tend.app", category: "HabitRepository")

    init(container: ModelContainer, reminders: ReminderService) {
        self.container = container
        self.context = container.mainContext
        self.reminders = reminders
    }

    func habits() -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.createdAt)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func insert(_ habit: Habit) {
        habit.sortOrder = habits().count
        context.insert(habit)
        commit()
        syncReminder(for: habit)
    }

    func update(_ habit: Habit) {
        commit()
        syncReminder(for: habit)
    }

    func delete(_ habit: Habit) {
        reminders.cancel(id: habit.id.uuidString)
        context.delete(habit)
        commit()
    }

    /// One step toward the goal; past the goal it starts over. For simple habits this is a toggle.
    func increment(_ habit: Habit, on day: Date) {
        let start = calendar.startOfDay(for: day)
        if let completion = completion(of: habit, on: start) {
            if completion.count >= max(habit.target, 1) {
                context.delete(completion)
            } else {
                completion.count += 1
            }
        } else {
            insertCompletion(for: habit, on: start, count: 1)
        }
        commit()
    }

    /// Done ⇄ not done in one tap, whatever the goal.
    func toggle(_ habit: Habit, on day: Date) {
        let start = calendar.startOfDay(for: day)
        let target = max(habit.target, 1)
        if let completion = completion(of: habit, on: start) {
            if completion.count >= target {
                context.delete(completion)
            } else {
                completion.count = target
            }
        } else {
            insertCompletion(for: habit, on: start, count: target)
        }
        commit()
    }

    func reset(_ habit: Habit, on day: Date) {
        guard let completion = completion(of: habit, on: calendar.startOfDay(for: day)) else { return }
        context.delete(completion)
        commit()
    }

    func setArchived(_ habit: Habit, _ archived: Bool) {
        habit.isArchived = archived
        commit()
        syncReminder(for: habit)
    }

    func restDays() -> Set<Date> {
        Set(((try? context.fetch(FetchDescriptor<RestDay>())) ?? []).map(\.day))
    }

    func toggleRest(on day: Date) {
        let start = calendar.startOfDay(for: day)
        let descriptor = FetchDescriptor<RestDay>(predicate: #Predicate { $0.day == start })
        if let existing = try? context.fetch(descriptor).first {
            context.delete(existing)
        } else {
            context.insert(RestDay(day: start))
        }
        commit()
    }

    /// `date,habit,count` per check-in, oldest first.
    func checkInsCSV() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let rows = habits()
            .flatMap { habit in habit.completions.map { (day: $0.day, name: habit.name, count: $0.count) } }
            .sorted { $0.day < $1.day }
            .map { row in
                let name = row.name.replacingOccurrences(of: "\"", with: "\"\"")
                return "\(formatter.string(from: row.day)),\"\(name)\",\(row.count)"
            }
        return (["date,habit,count"] + rows).joined(separator: "\n")
    }

    /// Writes the CSV to a temporary file for sharing.
    func exportCheckIns() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Tend check-ins.csv")
        try Data(checkInsCSV().utf8).write(to: url, options: .atomic)
        return url
    }

    func requestReminderPermission() async -> Bool {
        await reminders.requestAuthorization()
    }

    private func completion(of habit: Habit, on day: Date) -> Completion? {
        habit.completions.first { $0.day == day }
    }

    private func insertCompletion(for habit: Habit, on day: Date, count: Int) {
        let completion = Completion(day: day, count: count)
        context.insert(completion)
        completion.habit = habit
    }

    private func syncReminder(for habit: Habit) {
        let id = habit.id.uuidString
        guard let time = habit.reminder, !habit.isArchived else {
            reminders.cancel(id: id)
            return
        }
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        let plan = ReminderService.Plan(
            id: id,
            title: habit.name,
            body: habit.intention,
            weekdays: habit.weekdays,
            hour: parts.hour ?? 9,
            minute: parts.minute ?? 0
        )
        Task { await reminders.schedule(plan) }
    }

    private func commit() {
        do {
            try context.save()
        } catch {
            log.error("Save failed: \(error.localizedDescription)")
        }
        revision += 1
    }
}
