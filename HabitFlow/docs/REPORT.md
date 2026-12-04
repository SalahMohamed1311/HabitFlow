# HabitFlow
## Smart Habit Tracker — University Project Report

**Tagline:** Build Better Habits, One Day at a Time.

Institution: [enter institution]  
Course / supervisor: [enter details]  
Team members and IDs: [enter five actual members]  
Submission date: [enter date]  
Source version / commit: [enter verified revision]

> Document status: report content prepared from written source. Application execution, test outcomes and screenshots have not been supplied. Replace only the clearly marked evidence fields after local verification. Do not describe planned results as observed results.

## 1. Introduction
HabitFlow is a mobile habit-tracking application written in Flutter and Dart for Android and iOS. It combines recurring habits, daily check-ins, historical views, motivational quotes, reminders and progress feedback. Its local-first design allows core habit management without a network connection.

## 2. Problem statement
People often struggle to maintain routines because intentions are not translated into small repeatable actions, progress is difficult to see, and inconsistent tools provide little historical context. A tracker should make entering and checking habits simple while providing understandable, honest feedback. It should retain past records when a habit changes and remain usable offline.

## 3. Objectives
- Implement validated creation, modification, deletion and daily completion of habits.
- Persist relational habit data reliably with SQLite.
- Separate presentation, business state and platform/data services.
- Display progress, scheduled-day streaks, calendar history and achievements derived from actual records.
- Integrate and parse a public REST quote response with safe offline behavior.
- Persist user preferences and provide opt-in local notifications.
- Supply maintainable code, authored tests and transparent verification materials.

## 4. Technologies used
Flutter provides cross-platform widgets and Material 3. Dart supplies typed null-safe models and asynchronous services. Provider/ChangeNotifier coordinates observable state. sqflite stores relational records. shared_preferences stores small settings/cache values. http retrieves motivational quotes. fl_chart renders consistency charts. table_calendar supports date selection. flutter_local_notifications, timezone and flutter_timezone support local wall-time scheduling. intl formats dates. path builds portable database paths. flutter_test and sqflite_common_ffi support authored local tests.

The authored baseline is Flutter ≥3.35, Dart ≥3.9, Android API 24 minimum/35 compile target, and iOS 13 or the selected SDK's higher minimum. These are source targets; actual resolved toolchain versions must be recorded after setup.

## 5. System architecture
```text
Screens / reusable widgets
        ↓ observes and invokes
HabitProvider | SettingsProvider | ThemeProvider
        ↓
DatabaseHelper | QuoteService | PreferencesService | NotificationService
        ↓                ↓              ↓                  ↓
SQLite                HTTPS REST    SharedPreferences   Device OS
        ↓
DatabaseSnapshot → StatisticsEngine → progress / streaks / achievements
```

Widgets do not execute SQL or HTTP requests. The provider refreshes a coherent snapshot after successful transactional writes. A pure calculation engine derives feedback from typed lists, making rules independently testable. Platform failures, particularly reminder scheduling, are reported separately from successful habit persistence.

## 6. Database design
The mandatory tables are habits, categories and habit_logs. Habits reference categories; logs reference habits. Each habit/date pair is unique, preventing duplicate daily check-ins. completed_at is present only for a done log. Foreign-key deletion restrictions protect referenced history.

Version 2 adds deleted_at and habit_revisions. The latter stores effective-dated schedule and presentation snapshots. Earlier calendar days are evaluated using the revision effective at that time rather than today's edited frequency. Same-day edits intentionally use the last revision; an existing completion remains represented. Deletion uses a tombstone, preserving records. Migration adds/backfills structures instead of dropping data. See DATABASE.md for complete schema and limitations.

## 7. Main application features
The authored application includes animated branding, three-page onboarding, a daily dashboard with actual progress, validated habit forms, icons/colors/categories, recurring schedules, search/filter, day/week/month insights, calendar history/corrections, category management, persistent themes, opt-in reminders and derived milestone badges. Responsive navigation switches between a bottom bar and rail. Empty/loading/error states are included rather than displaying sample progress.

Statistics divide completed opportunities by real eligible opportunities through today. Week-to-date begins Monday. Non-scheduled weekdays do not interrupt a streak; missed scheduled days and inactive periods do. Today's unfinished opportunity does not immediately erase an existing current streak. No opportunities produces zero rather than a misleading perfect score.

## 8. REST API integration
QuoteService requests `https://dummyjson.com/quotes/random`. Quote.fromJson validates the JSON id/quote/author fields and returns a typed object. Responses must be HTTP 200 and complete within ten seconds. A daily cached quote is reused; manual refresh bypasses date reuse. Network, HTTP and malformed-response failures return a previous quote or local fallback with a visible message. Habit data is not uploaded to the endpoint.

## 9. Notifications and platform configuration
Users enable notifications explicitly in Settings and select optional reminder wall times per habit. Scheduled weekdays become timezone-aware inexact weekly requests. A 60-request cap avoids exceeding the iOS pending-request ceiling. Android configuration includes runtime notification and reboot permissions, receivers, desugaring and a monochrome icon. Delivery remains subject to OS permission, Focus/battery restrictions and device behavior. Exact delivery and per-habit notification deep linking are not claimed.

## 10. Screenshots — evidence placeholders
Insert actual screenshots from your local build. These labels are placeholders, not screenshot evidence.

| Figure | Required real capture | Evidence file / date |
|---|---|---|
| 1 | Splash and onboarding | [not captured] |
| 2 | Today dashboard with real user data | [not captured] |
| 3 | Add/edit form and validation | [not captured] |
| 4 | Light and dark themes | [not captured] |
| 5 | Statistics with recorded history | [not captured] |
| 6 | Calendar selected date, complete/missed entries | [not captured] |
| 7 | Category creation/filter | [not captured] |
| 8 | Settings and permission flow | [not captured] |
| 9 | Achievements with honest progress | [not captured] |
| 10 | Actual notification on target device | [not captured] |

## 11. Testing plan and results status
Authored automated suites address model/date serialization, malformed API input, progress/streak rules, SQLite CRUD/constraints, v1→v2 migration, mocked HTTP caching/fallback, onboarding persistence and progress rendering. Manual cases cover navigation, offline use, data retention, permission flows, timezone/DST behavior, notification limits, responsive layouts and relaunch persistence.

**Execution status: not run during authoring. No passing count, coverage percentage, performance measurement or successful build is asserted.**

Local verification record:
- Flutter/Dart/resolved package versions: [pending]
- Device/OS: [pending]
- Static analysis output: [pending]
- Automated test output: [pending]
- Manual case outcomes and issues: [pending]
- Real screenshot directory: [pending]

## 12. Team organization
The proposed five areas are architecture/integration; CRUD/SQLite; UI/UX/screens; statistics/calendar/achievements; API/settings/notifications. TEAM.md maps exact files and integration contracts. Replace this proposal with an honest record of actual member work and reviews before submission.

## 13. Limitations and future work
Execution and device verification remain outstanding. The current source has no authentication, cloud backup, permanent purge, custom weekday selection, export or web/desktop production target. Notification request limits and OS delivery constraints are explicit. Historical schedules are day-granular, not intraday event-sourced. All snapshots are loaded into memory, suitable for personal volumes but a future optimization target. Further work includes broader widget/integration coverage, real-device accessibility checks and user-controlled backup/export.

## 14. Conclusion
HabitFlow's written implementation combines a reusable Flutter interface, transactional local persistence, observable state, deterministic calculations and a failure-tolerant REST integration. It is designed to meet the functional university requirements without inventing progress. Final conclusions about runtime quality and correctness must follow the team's actual local execution and documented evidence.

## References
- Flutter documentation: https://docs.flutter.dev/
- Dart documentation: https://dart.dev/guides
- Package API references: https://pub.dev/
- DummyJSON quotes documentation: https://dummyjson.com/docs/quotes
- SQLite foreign keys: https://www.sqlite.org/foreignkeys.html

These are reference URLs, not a claim they were fetched or checked during authoring.
