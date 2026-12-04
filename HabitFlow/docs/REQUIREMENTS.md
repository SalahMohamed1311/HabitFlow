# Features and requirement-to-implementation mapping

All entries below describe **written implementation**, not verified runtime outcomes.

| University / product requirement | Implementation |
|---|---|
| Add habits | AddEditHabitScreen → HabitProvider.saveHabit → transactional insert |
| Edit habits | Same validated form prefilled; provider/database update and dated revision |
| Delete habits | Confirmed form action → tombstone; history retained |
| ListView | HomeScreen habit list; calendar/category/statistics/settings lists |
| Done / Not Done | HabitCard checkbox → setDone update/insert unique log |
| Flutter Forms | Habit form and category dialog with GlobalKey<FormState> |
| Validation | Validators + required category + DB/service constraints |
| Multiple screens / navigation | AppShell tabs, MaterialPageRoute forms and achievements, onboarding |
| Provider | HabitProvider, ThemeProvider, SettingsProvider; ChangeNotifier |
| SharedPreferences | Theme/onboarding/notifications/daily quote cache |
| SQLite | DatabaseHelper; constraints, FK, transactions, version-2 migration |
| REST API | QuoteService HTTP GET, timeout, error/fallback behavior |
| Dart JSON model | Quote.fromJson + validation + toJson cache serialization |
| Material 3 light/dark | AppTheme + persistent theme provider |
| Splash | Tween opacity/translation, timed entry transition |
| Onboarding | Three PageView pages, skip/finish persistence, replay in settings |
| Daily dashboard | Local date greeting, actual completed/remaining counts and progress |
| Frequency | Daily / weekdays / weekends, used in calculations and reminder scheduling |
| Optional reminders | Local-time picker, OS permission and opt-in global preference |
| Statistics | Day/week-to-date/month-to-date summaries and fl_chart bars |
| Streaks | Pure engine skips unscheduled days, tolerates pending today, resets on misses/archive |
| Calendar | table_calendar selection, completed markers, missed/pending/completed records |
| Historical corrections | Selected past day's checkbox; future writes rejected |
| Categories | Real create/edit/delete-unused + active-habit filter + home chips |
| Search and completion filter | Case-insensitive title search; done/not-done filter |
| Achievements | Ten completion/streak badges derived from stored data |
| Archive/restore | Form archive action; Settings archived list for restoration |
| Loading state | Bootstrap, DB load, quote progress, save button |
| Error state | Bootstrap/database retry; mutation SnackBar; notification warning |
| Empty state | Home/history/category/statistics reusable EmptyState |
| Destructive confirmations | Habit delete, category delete, onboarding reset |
| Responsive layouts | Rail vs bottom bar, capped content, wrap metrics, scrolling forms |
| Reusable widgets | HabitCard, ProgressCard, QuoteCard, Metric, SectionTitle, dialogs |
| Tests written | Models, statistics, SQLite CRUD/constraints/migration, quote service, onboarding/progress widgets |
| Documentation/submission | README, architecture/schema/API, team/viva/demo, report and slide content |

## Calculation definitions
Daily rate = done records ÷ scheduled opportunities (with retained same-day completions included). Period rate = sum(done) ÷ sum(opportunities), not an unweighted average of percentages. Empty denominator yields zero. Future opportunities do not enter statistics.

Best streak = longest run of completed scheduled days for any single habit. Non-scheduled days do not interrupt it; an inactive period does. Current streak allows today to remain pending but not an earlier missed scheduled day. It is not a claim of consecutive elapsed 24-hour periods. Milestones use all-time done log count or the best single-habit streak, and are recalculated when history is corrected.

## Explicit scope boundaries
No cloud backup, authentication, weekly-X-times targets, arbitrary custom weekdays, automatic completion, deep-link routing from notification payloads, remote push, exact alarm guarantee, permanent purge UI, production desktop/web support, or fabricated sample habits. The public quote service is the only network integration. Default categories are seeded; all user progress starts at zero.
