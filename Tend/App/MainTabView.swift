//
//  MainTabView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Bottom tabs. Each navigating tab owns its own router, stack and form sheet.
//

import SwiftUI

struct MainTabView: View {
    let container: AppContainer
    @State private var tab = AppTab.today
    @State private var todayRouter = AppRouter()
    @State private var calendarRouter = AppRouter()
    @State private var habitsRouter = AppRouter()

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "checkmark.circle", value: AppTab.today) {
                stack(router: todayRouter) { container.makeTodayView(router: todayRouter) }
            }
            Tab("Calendar", systemImage: "calendar", value: AppTab.calendar) {
                stack(router: calendarRouter) { container.makeCalendarView(router: calendarRouter) }
            }
            Tab("Habits", systemImage: "square.grid.2x2", value: AppTab.habits) {
                stack(router: habitsRouter) { container.makeHabitsView(router: habitsRouter) }
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                NavigationStack { container.makeSettingsView() }
            }
        }
    }

    private func stack(router: AppRouter, @ViewBuilder root: () -> some View) -> some View {
        @Bindable var router = router
        return NavigationStack(path: $router.path) {
            root()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .habitDetail(let habit):
                        container.makeHabitDetailView(habit: habit, router: router)
                    }
                }
        }
        .sheet(item: $router.sheet) { sheet in
            NavigationStack {
                container.makeHabitFormView(sheet: sheet, router: router)
            }
        }
    }
}

#Preview {
    MainTabView(container: AppContainer(inMemory: true))
}
