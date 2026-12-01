---
name: new-feature
description: Scaffold a new Tend screen (Model + View + ViewModel) following the project's MVVM pattern. Use when the user asks to add a screen or feature, e.g. "add a Settings screen", "add a weekly review".
---

# Scaffold a new Tend screen

`CLAUDE.md` is the source of truth. This skill is the checklist.

## Steps

1. Pick `<Name>` (PascalCase). Ask only if genuinely unclear.
2. Create `Tend/MVVM/<Name>/` with exactly:
   - `<Name>Model.swift` — `enum <Name>Model` namespacing view-state types and static choices.
   - `<Name>ViewModel.swift` — `@Observable final class <Name>ViewModel` (MainActor by default isolation). Dependencies through `init`: `HabitRepository`, `HabitStatsService`, `router: any Routing`. Intent methods read as events (`didTap…`, `didSelect…`). Expose `var revision: Int { repository.revision }` if the screen shows stored data.
   - `<Name>View.swift` — `@State private var viewModel` set in `init(viewModel:)` with `_viewModel = State(initialValue:)`. `.onAppear { viewModel.load() }` and `.onChange(of: viewModel.revision) { viewModel.load() }`. Small subviews are private members.
3. Wire it:
   - Add `make<Name>View(...)` to `App/AppContainer.swift`.
   - Pushed screen: add a `Route` case, map it in `MainTabView.stack(router:root:)`. New tab: add an `AppTab` case and a `Tab` in `MainTabView` (own `AppRouter` if it navigates). Modal: add a `Sheet` case and handle it in `AppContainer.makeHabitFormView` or a new factory.
4. Data: new stored fields go on the `@Model` types in `Domain/Models/Habit/` (add a default value so SwiftData migrates lightly). New maths goes in `HabitStatsService` with a test. View models never touch `ModelContext` or `ReminderService`.
5. Style: only `Color.appBackground` / `.appSurface` / `.appTrack` / `.accent` / `HabitColor`, `AppSpacing`, system text styles. No new colours outside `scripts/make_colors.py`.
6. `#Preview` builds through `AppContainer(inMemory: true)`.
7. Every file starts with the standard header (author Rakhim Abdullayev, `DD.MM.YYYY`).
8. Verify: `make project && make test`.
