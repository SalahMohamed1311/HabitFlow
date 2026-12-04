# Five-member contribution and integration plan

This is a **proposed ownership plan**, not a claim that five people already performed the work. Replace Member labels with real names and record actual contributions for submission.

| Member | Primary responsibility | Owned files |
|---|---|---|
| 1 | Architecture and integration | lib/main.dart, lib/app.dart, lib/screens/app_shell.dart, pubspec.yaml, analysis_options.yaml, platform_overlays/, README.md, DELIVERY.md, docs/ARCHITECTURE.md |
| 2 | Habit CRUD and SQLite | lib/database/database_helper.dart; models/habit_model.dart, habit_log_model.dart, category_model.dart; providers/habit_provider.dart; test/database_test.dart, migration_test.dart; docs/DATABASE.md |
| 3 | UI/UX and main screens | lib/utils/app_theme.dart, validators.dart; lib/widgets/*; screens/splash_screen.dart, onboarding_screen.dart, home_screen.dart, add_edit_habit_screen.dart, categories_screen.dart; test/screens_test.dart |
| 4 | Statistics/calendar/streaks/achievements | lib/services/statistics_engine.dart; models/achievement_model.dart; utils/date_utils.dart; screens/statistics_screen.dart, calendar_screen.dart, achievements_screen.dart; test/statistics_engine_test.dart |
| 5 | API/settings/notifications | lib/services/quote_service.dart, preferences_service.dart, notification_service.dart; models/quote_model.dart; providers/settings_provider.dart, theme_provider.dart; screens/settings_screen.dart; test/quote_service_test.dart, models_test.dart; docs/REST_API.md, PLATFORM_SETUP.md |

## Independent integration contracts
- Member 2 exposes `DatabaseSnapshot`, `saveHabit`, `setDone`, `setArchived`, category operations and soft deletion. Models use stable fields and icon keys; no widget dependency.
- Member 4 consumes model lists and injected `today`; the engine returns records/progress/badges without DB or UI calls. Scheduling semantics must be reviewed jointly with Member 2.
- Member 5 exposes fallible service methods, handles API fallback and permissions, and never assumes notification delivery. Member 2's provider invokes reminder synchronization after committed writes.
- Member 3 renders provider state and sends intents; no raw SQL or direct HTTP inside widgets. Form data constructs typed Habit/Category objects.
- Member 1 owns dependency wiring and resolves contract changes before merging. Only Member 1 edits pubspec/platform configuration by default.

## Branches and handoffs
Suggested branches: integration, persistence, experience, insights, services. Agree model signatures first; merge persistence+calculations, then services/providers, then UI. Require a peer to review migrations, timezone behavior, asynchronous context safety and data retention. Each member runs their actual local checks and records evidence; a team member should not sign off on an unexecuted test. Keep secrets and signing keys out of version control.

Shared documentation (REQUIREMENTS, TEST_PLAN, REPORT, PRESENTATION, VIVA, DEMO_SCRIPT) is maintained by Member 1 with feature-owner review. Before submission replace the plan with an honest per-member contribution log, including date, change, commit/reference and reviewer.
