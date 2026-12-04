# Architecture

## Layers

```text
Flutter screens and reusable widgets
         ↓ user intents / observes ChangeNotifier
HabitProvider     ThemeProvider     SettingsProvider
     ↓                  ↓                  ↓
DatabaseHelper    PreferencesService   NotificationService
QuoteService            SharedPreferences
     ↓
http + JSON / SharedPreferences quote cache

DatabaseSnapshot → pure StatisticsEngine → progress / streaks / badges
DatabaseHelper → sqflite → SQLite device file
```

`main.dart` only initializes Flutter bindings and mounts the bootstrap. `app.dart` loads preferences with retry, constructs dependencies, wires Providers and chooses splash/onboarding/shell. The shell handles responsive navigation and foreground lifecycle rescheduling. A midnight timer refreshes date-dependent views and quotes while the app is open.

## File responsibilities
- Models: typed serialization and enums; no platform APIs. Dates are local calendar keys; timestamps use ISO-8601.
- DatabaseHelper: foreign keys, creation, migrations, transactions, soft-delete metadata, revision snapshots, unique log updates, referential category restrictions.
- StatisticsEngine: pure deterministic computations with injected date and snapshot. Not coupled to Provider or SQLite, simplifying unit tests.
- HabitProvider: immutable public lists, loading/error/mutation state, search/filter query, snapshot refresh, reminder synchronization and quote state.
- ThemeProvider: reads/writes persisted theme before notifying.
- SettingsProvider: onboarding and notification permission/persistence; scheduling delegated to HabitProvider.
- QuoteService: HTTP transport, schema validation, caching and offline fallback. Client injection enables deterministic mocked tests.
- NotificationService: device timezone, opt-in permission, repeating weekday schedules and bounded request count.
- UI: Forms validate before provider calls; all destructive actions use confirmation; asynchronous errors use SnackBar or persistent load/warning states.

## Concurrency and failure semantics
HabitProvider rejects concurrent writes. Database writes are transactional; a log is never replaced using delete-and-reinsert. A write may succeed even if reminder synchronization fails: warnings distinguish this from database failure. A post-write refresh failure says the change was saved and requests retry. The UI never reports notification delivery as guaranteed.

Database opening is memoized; a failed open can be retried. Snapshot reads use one transaction. UI calculations run against a coherent snapshot. The initial implementation loads all local records; for very large datasets, move range queries and aggregation into a repository/SQL layer. Current calculations prioritize understandable correctness for personal habit volumes, not unbounded enterprise data.

## Historical semantics
Revisions are effective from a local day. Earlier calendar days retain their schedule and presentation metadata. Same-day edits intentionally share a last-write-wins revision; intraday event sourcing is not implemented. Already-completed logs remain represented even if that day's schedule becomes inactive. Archive breaks a streak; non-scheduled weekdays do not. Historical corrections recalculate milestones rather than preserving an unrelated achievement cache.

## UI system
Material 3 seeded teal palette, warm neutral background, 24px card radius, 12–24px spacing, restrained accent colors, system fonts and offline-safe vector icons. Compact devices use NavigationBar; widths ≥760 use NavigationRail; content width caps at 1000. Pages scroll rather than assume fixed heights. Progress, splash, page and onboarding transitions use Flutter animation primitives. Theme and icon constants are centralized; common states, metrics, cards, dialogs and width constraints are reused.

## Phases / integration
1. Domain/date helpers → database → deterministic calculations.
2. Preferences/quote/notifications → providers.
3. Theme/widgets → forms/pages → application bootstrap.
4. Tests/platform overlays → documentation/submission content.

All four source-authoring phases are delivered in this folder. Execution and validation remain outstanding.
