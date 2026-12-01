# Tend

A calm, minimal habit tracker for iPhone, built on habit-formation research: start tiny, anchor to a cue, never miss twice, and give it about 66 days.

- SwiftUI + SwiftData, iOS 18, no dependencies
- Tabs: Today (colour cards with daily goals like 3/8 glasses, swipeable week strip, jump to any day), Calendar (month view, rest days, log any past day), Habits (all habits, strength), Settings (light / dark / system theme)
- Never-miss-twice streaks, best streak, last-30-days rate, habit strength, month calendar, 16-week history
- Archive habits, export check-ins as CSV
- Reminders phrased as "After I …, I will …"

```sh
brew install xcodegen
make project && open Tend.xcodeproj
make test
```

See [`docs/design.md`](docs/design.md) for research and design decisions, [`CLAUDE.md`](CLAUDE.md) for architecture.
