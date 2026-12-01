# Tend design notes

Research date: 1 Dec 2026.

## What the best App Store habit trackers do

| App | Strength | What Tend takes |
|---|---|---|
| Streaks | Minimal, iOS-native, one-time price; capped habit count | One-tap check-in, ring progress, calm grid |
| HabitKit | GitHub-style history grid | 16-week history grid on habit detail |
| Atoms (James Clear) | Teaches habit science in tiny lessons | Onboarding of four principles, intention sentence |
| Habitify | Strong stats | One meaningful number (strength) instead of many charts |
| Longevity Master (reference repo) | Rich: calendar, rest days, best streak, 30-day rate, archive, export, programs, achievements, ratings, ads | Calendar, rest days, best streak, 30-day rate, archive, CSV export. Skipped: achievements, rating levels, programs, ads (extrinsic rewards and noise) |

Common complaints in reviews: streak resets after one miss feel punishing, too many stats, nagging notifications. Tend answers each one.

## Psychology behind the features

- **Habits take time and vary.** Lally et al. (UCL, 2010): median 66 days to peak automaticity, range 18–254 days. Tend shows "x / 66 to automatic" and says it varies.
- **One miss does not matter.** The same study found a single missed day had no significant effect; repeated misses did. Hence *never miss twice*: one miss keeps the streak, the second ends it.
- **Flexible goals help recovery.** People with built-in skip days returned the next day more often (55 % vs 37 %). Tend lets you choose days and nudges after a miss instead of resetting.
- **Implementation intentions.** "In situation X, I will do Y" (Gollwitzer) raises follow-through. The form asks "After I …" and reminders read that sentence.
- **Start tiny.** A two-minute version lowers the activation barrier (Fogg's Tiny Habits, Clear's two-minute rule).
- **Positive reinforcement.** A soft success haptic on check-in; supportive copy ("Small steps still count"); no guilt.

## Visual language

- Calm blue accent `#3A6FF8` (dark `#6B95FF`). Blue reads as trustworthy and calm; it avoids the urgency of red/orange.
- Eight muted habit tints (blue, indigo, teal, sage, plum, rose, sand, slate), each with a dark-mode variant.
- Off-white background `#F6F7F9`, white cards, no shadows, 18 pt corner radius, base-4 spacing, system type.
- Icon: an almost-closed ring with a check — a habit that is nearly automatic.

## Sources

- [UCL: How long does it take to form a habit?](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit)
- [UCL: Science of habits](https://www.ucl.ac.uk/epidemiology-health-care/research/behavioural-science-health/research/healthy-habits/science-of-habits)
- [BPS Research Digest: How to form a habit](https://bps.org.uk/research-digest/how-form-habit)
- [Scientific American: How long does it really take to form a habit?](https://www.scientificamerican.com/article/how-long-does-it-really-take-to-form-a-habit/)
- [Toolfinder: Best habit trackers for iOS 2026](https://toolfinder.co/best/habit-trackers-ios)
- [Macaron: Streaks review 2026](https://macaron.im/blog/streaks-habit-tracker-app-review-2026)
