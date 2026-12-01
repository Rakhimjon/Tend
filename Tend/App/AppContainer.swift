//
//  AppContainer.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Composition root: builds storage, services and repositories, and makes screens.
//

import SwiftData
import SwiftUI

final class AppContainer {
    let modelContainer: ModelContainer
    let repository: HabitRepository
    let stats = HabitStatsService()

    /// `inMemory` gives previews and tests a throwaway store.
    init(inMemory: Bool = false) {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        do {
            modelContainer = try ModelContainer(for: Habit.self, Completion.self, RestDay.self, configurations: configuration)
        } catch {
            fatalError("Could not open the habit store: \(error)")
        }
        repository = HabitRepository(container: modelContainer, reminders: ReminderService())
    }

    func makeTodayView(router: any Routing) -> TodayView {
        TodayView(viewModel: TodayViewModel(repository: repository, stats: stats, router: router))
    }

    func makeHabitsView(router: any Routing) -> HabitsView {
        HabitsView(viewModel: HabitsViewModel(repository: repository, stats: stats, router: router))
    }

    func makeCalendarView(router: any Routing) -> CalendarView {
        CalendarView(viewModel: CalendarViewModel(repository: repository, stats: stats, router: router))
    }

    func makeSettingsView() -> SettingsView {
        SettingsView(viewModel: SettingsViewModel(repository: repository))
    }

    func makeHabitDetailView(habit: Habit, router: any Routing) -> HabitDetailView {
        HabitDetailView(viewModel: HabitDetailViewModel(habit: habit, repository: repository, stats: stats, router: router))
    }

    func makeHabitFormView(sheet: Sheet, router: any Routing) -> HabitFormView {
        let habit: Habit? = switch sheet {
        case .newHabit: nil
        case .editHabit(let habit): habit
        }
        return HabitFormView(viewModel: HabitFormViewModel(habit: habit, repository: repository, router: router))
    }

    func makeSplashView(onFinished: @escaping () -> Void) -> SplashView {
        SplashView(viewModel: SplashViewModel(), onFinished: onFinished)
    }

    func makeOnboardingView(onFinish: @escaping () -> Void) -> OnboardingView {
        OnboardingView(viewModel: OnboardingViewModel(onFinish: onFinish))
    }
}
