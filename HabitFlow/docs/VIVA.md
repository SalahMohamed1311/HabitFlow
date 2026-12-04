# Viva questions and answers

1. **What problem does HabitFlow solve?** It helps users define small recurring actions, check them off, and understand consistency using recorded history instead of memory.
2. **Why Flutter?** One Dart UI/business-code base targets Android and iOS while Material 3 and reusable widgets provide coherent responsive experiences.
3. **Why Provider?** ChangeNotifier exposes observable state and user intents without requiring widgets to own data access. Separate theme/settings providers avoid mixing unrelated concerns.
4. **Why SQLite rather than SharedPreferences for habits?** Relational data needs foreign keys, date uniqueness, transactions, migrations and efficient queries. SharedPreferences is suitable for small settings/cache values, not a relational log store.
5. **How do you prevent duplicate daily logs?** A database UNIQUE(habit_id,date) constraint plus transactional lookup/update/insert. UI button disabling alone is insufficient.
6. **How is deletion compatible with history preservation?** Habit deletion sets deleted_at and an inactive revision. Its row/logs remain, and history/statistics still use them.
7. **Why add a revisions table?** Recomputing last month's schedule from today's frequency would falsify history. Dated snapshots retain previous calendar-day schedules. Same-day last-write-wins is an explicit limitation.
8. **What is a streak?** Consecutive completed scheduled opportunities. Unscheduled weekend days can be skipped; a missed scheduled day breaks the run. An unfinished today does not erase yesterday's current streak yet.
9. **How is period completion computed?** Sum of completed records divided by sum of actual opportunities through today. Zero opportunities yields zero; it is not an average of daily percentages.
10. **What does JSON parsing do?** Quote.fromJson validates the response types/required content and constructs a typed Quote. UI code does not inspect arbitrary JSON fields.
11. **What happens when the API fails?** A timeout/HTTP/network/schema failure returns a cached or built-in quote with an honest message. SQLite CRUD stays available offline.
12. **How are reminders implemented?** Timezone-aware inexact weekly local requests for selected weekdays, after opt-in permission. No backend, push token or exact-alarm special access is needed.
13. **Why a request cap?** iOS limits pending local requests. Daily habits cost seven weekly requests, so the app caps all platforms at 60 and clears schedules/shows a warning if exceeded.
14. **Are reminders guaranteed to arrive precisely on time?** No. OS permission, Focus, battery policy and inexact scheduling affect delivery. Real devices must be checked.
15. **How does migration avoid data loss?** Version 2 adds columns/tables and backfills baseline revisions. It never drops habits/logs. Older unrecorded schedule edits cannot be reconstructed.
16. **Why use local date keys instead of UTC midnight?** A habit opportunity belongs to the user's calendar day. Date arithmetic uses calendar construction rather than fixed 24-hour durations, avoiding DST day skips.
17. **How are achievements stored?** They are derived, not separately cached. Historical corrections automatically recalculate eligibility; unchecking can relock a badge.
18. **What tests were written?** Model/date, progress/streak, SQLite CRUD/constraints/migration, mocked quote service and onboarding/progress widget tests. Execution status must be reported from the actual owner's run; none were run during source authoring.
19. **How is the app responsive?** A bottom navigation bar switches to a rail at 760 logical pixels; content width is capped; forms/lists scroll; metrics use Wrap and cards use flexible text space.
20. **What would you improve next?** More end-to-end tests, accessible large-text audits, user-controlled backup/export, granular query performance for huge histories, custom weekdays and optional cloud synchronization with a privacy model.
