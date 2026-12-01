# Tend — AGENTS.md

Instruction file for Codex, OpenCode, Gemini CLI and other coding agents.
[`CLAUDE.md`](CLAUDE.md) holds the full rules; when the two disagree, follow `CLAUDE.md`.

Minimal iPhone habit tracker. SwiftUI + SwiftData, iOS 18, Swift 6 (MainActor default isolation). No third-party dependencies.

## Must keep

- Product rules: start tiny, anchor with a cue ("After I …"), never miss twice, strength over perfection (~66 days). See `docs/design.md`.
- Bottom tabs: Today, Calendar, Habits, Settings (`App/MainTabView.swift`). Theme (system/light/dark) in Settings via `AppTheme`.
- Rest days never count as misses; pass `rest:` to every `HabitStatsService` call. Archived habits leave Today, Calendar and reminders.
- Calm, minimal UI. Blue accent, muted habit colours, no orange, no gamified noise.
- MVVM: `MVVM/<Name>/` holds exactly `<Name>Model`, `<Name>View`, `<Name>ViewModel`. `AppContainer` builds everything. View models use `HabitRepository` and `any Routing`, never `ModelContext` or services.
- One type per file, standard file header (Created by Rakhim Abdullayev on DD.MM.YYYY).
- Project file comes from `project.yml` (XcodeGen). Run `make project` after adding files.

## Commands

```sh
make project   # regenerate Tend.xcodeproj
make build     # compile for the simulator
make test      # Swift Testing suite
make assets    # regenerate colours and app icon
```

## Skills

`.agents/skills` (same as `.claude/skills`): `new-feature` for new screens, `swiftui-pro` for reviews, plus fal3 Swift/Apple skills for SwiftUI, architecture, SwiftData, testing, accessibility, animation, widgets, performance and concurrency, and rshankras skills for TipKit, review prompts, What's New, localization, UX writing, SF Symbols and App Store launch. No streak freezes, confetti, badges or random rewards.
