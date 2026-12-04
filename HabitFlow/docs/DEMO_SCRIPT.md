# Demonstration script — approximately 7 minutes

This is a planned demonstration, not evidence that it was executed. Use your verified local build and real captured history. Do not claim a long streak on a fresh installation.

## Before presenting
Resolve dependencies, analyze, test and build locally. Check the quote endpoint and notification permission on the actual demo device. Prepare a device with genuine recorded history if demonstrating multi-day statistics. Bring an offline fallback plan. Fill names/contributions and test results honestly.

## 0:00–0:40 — Problem and opening
“HabitFlow helps people turn small repeated actions into visible progress. It is a local-first Flutter application for Android and iOS.” Open the app, show branding and first-launch introduction (or use replay introduction). Mention skip/finish is persistent.

## 0:40–2:00 — Real CRUD and validation
Tap New habit. Submit an empty form to show inline validation. Enter “Read for 15 minutes”, a reason, Learning category, weekday schedule, book icon, accent color and optional reminder. Save. Edit the habit title and show persisted changes. Explain why actions go through Provider and SQLite rather than staying in a temporary widget list.

## 2:00–2:45 — Dashboard and filters
Toggle the habit done/not done. Show actual progress/count changes. Search for “read”, change category and completion filters, then clear them. Relaunch only if locally verified to demonstrate persistence. Show API quote and manual refresh; turn off network to show saved/fallback behavior without blocking habits.

## 2:45–3:45 — Honest insights/history
Open Insights. Select day/week/month and explain weighted completion rate. Open History; select a genuine past day, show completed/missed records and correct one if suitable. Explain that future completions are disallowed and prior-day schedules survive edits. If no multi-day history exists, say so and demonstrate the zero/empty states instead.

## 3:45–4:30 — Categories and retention
Create a new category, edit it, filter its habits. Try deleting a referenced category and explain foreign-key protection. Archive a habit and restore it from Settings. Delete a throwaway habit after confirming; explain that logs are retained through a tombstone rather than erased.

## 4:30–5:15 — Settings and achievements
Switch light/dark/automatic themes. Open Achievements and distinguish unlocked real milestones from locked targets. Explain why correcting logs recalculates badges. Show notification opt-in; do not promise instant delivery of an inexact reminder.

## 5:15–6:15 — Architecture and technology
Present layer diagram and schema. Point to UNIQUE(habit_id,date), FK constraints, schedule revisions, Quote.fromJson, timeout/fallback and the pure StatisticsEngine. Mention platform-specific notification configuration.

## 6:15–7:00 — Verification and conclusion
Show only actual local test output/screenshots. Identify unresolved issues if any. Explain the five ownership areas and say: “HabitFlow combines offline reliability, useful feedback and a clear architecture. Next steps are broader device testing and user-controlled backup.”
