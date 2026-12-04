# HabitFlow — PowerPoint content (13 slides)

## Presentation design
16:9 widescreen. Warm off-white background (#F5F7F4), dark charcoal text, teal accent (#167D6B), violet secondary accent. Use a system sans-serif font, titles 32–40pt and body 20–24pt. Keep code snippets short. Use actual screenshots in rounded frames; never render fictional screen captures as evidence. Put speaker notes in PowerPoint's notes pane. Export a real .pptx locally after inserting names, screenshots and verified results.

---

## Slide 1 — HabitFlow
**Build Better Habits, One Day at a Time.**
- Smart Habit Tracker
- Flutter • Android & iOS • Local-first
- [Five member names / institution / date]

Visual: simple leaf icon and generous whitespace, not a fake app screenshot.

Notes: Introduce the project and team. State whether the demonstrated build has been locally verified.

---

## Slide 2 — The problem
- Good intentions are easy to forget.
- Consistency is hard to see without a record.
- Network dependence can interrupt simple tracking.
- Editing a routine should not erase its past.

Notes: Describe a relatable example such as daily reading, without inventing user-study results.

---

## Slide 3 — Our solution
- Define small, recurring actions.
- Check in with one tap.
- See honest progress and history.
- Receive optional reminders and encouragement.

Visual: four simple icons with one sentence each.

Notes: Emphasize practical behavior over decorative screens.

---

## Slide 4 — Technology stack
- Flutter + Dart / Material 3
- Provider + ChangeNotifier
- SQLite / sqflite + SharedPreferences
- HTTP + typed JSON models
- fl_chart + table_calendar
- Local notifications + timezone support

Notes: Mention each package's role, not a claimed benchmark.

---

## Slide 5 — Architecture
```text
Screens → Providers → Data / Platform Services
                        ├ SQLite
                        ├ HTTPS quotes
                        ├ Preferences
                        └ Local notifications
Snapshot → StatisticsEngine → progress / streaks / badges
```

Notes: Explain separation of concerns and pure calculation tests.

---

## Slide 6 — Database and retention
- categories → habits → habit_logs
- Unique habit + local date
- Foreign keys and transactions
- Dated habit_revisions
- Soft delete preserves history

Visual: clean ER diagram using four boxes and relationship lines.

Notes: An edited weekday schedule must not silently rewrite last month. Same-day last-write-wins is explicit.

---

## Slide 7 — Habit management
- Validated create/edit form
- Category, schedule, icon and color
- Done/not-done, search and filters
- Archive, restore and confirmed delete

**[REAL SCREENSHOT PLACEHOLDER: dashboard and habit form]**

Notes: Demonstrate one real insert and completion toggle.

---

## Slide 8 — Insights, history and milestones
- Weighted day/week/month completion
- Consecutive scheduled-day streaks
- Calendar and historical corrections
- Badges derived from real records

**[REAL SCREENSHOT PLACEHOLDER: chart, calendar and achievements]**

Notes: If no multi-day data exists, show honest empty states rather than simulated progress.

---

## Slide 9 — REST API and offline behavior
- GET dummyjson.com/quotes/random
- Quote.fromJson validates response
- Ten-second timeout and safe failure path
- Daily cache / built-in offline fallback
- Habits remain usable without the API

Notes: Show a short expected schema, clearly labeled illustrative rather than a captured live response.

---

## Slide 10 — Personalization and reminders
- Persisted light/dark/system theme
- Persistent onboarding state
- Opt-in permission and local wall time
- Inexact weekly requests, maximum 60
- Visible warnings for scheduling failures

**[REAL SCREENSHOT PLACEHOLDER: settings and actual device notification]**

Notes: Do not guarantee exact delivery; explain OS restrictions and timezone resume sync.

---

## Slide 11 — Verification
- Authored: models, progress/streaks, CRUD/constraints
- Authored: migration, mocked HTTP, key widget tests
- Planned: real-device offline / permission / layout checks
- **Authoring status: tests and builds not executed**
- [Insert actual local results, versions and evidence only after running]

Notes: Replace pending evidence honestly. Never turn test source into a claimed passing result.

---

## Slide 12 — Five-member ownership
1. Architecture and integration
2. Habit CRUD and SQLite
3. UI/UX and main screens
4. Statistics, calendar and achievements
5. API, settings and notifications

[Replace with actual names and contributions before submission.]

Notes: Explain module contracts and cross-review; this is a proposed division until completed work is recorded.

---

## Slide 13 — Conclusion and next steps
- Clear routines, honest feedback, offline-first storage
- Maintainable separation of UI, state and data
- Next: local verification, wider device/accessibility tests
- Future: user-controlled backup/export and custom schedules

**Thank you — Questions?**

Notes: Conclude with demonstrated behavior only. Acknowledge unresolved issues found during local execution.
