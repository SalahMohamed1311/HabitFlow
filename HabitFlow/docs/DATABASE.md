# SQLite design

Database: `habitflow.db`, schema version **2**. Foreign keys are enabled on every connection with PRAGMA foreign_keys = ON.

## Tables

### categories
| Column | Type / rule |
|---|---|
| id | INTEGER primary key autoincrement |
| name | TEXT not null, case-insensitive unique, nonblank |
| color | INTEGER not null, ARGB |
| icon | TEXT not null, stable icon key |

### habits
| Column | Type / rule |
|---|---|
| id | INTEGER primary key autoincrement |
| title | TEXT not null, trimmed length 1–80 |
| description | TEXT not null, default empty |
| category_id | INTEGER FK categories, deletion RESTRICT |
| frequency | TEXT enum daily / weekdays / weekends |
| color | INTEGER not null |
| icon | TEXT not null |
| reminder_time | nullable TEXT, local HH:mm, validated in data layer |
| created_at | TEXT not null, local ISO timestamp |
| is_archived | INTEGER boolean check |
| deleted_at | nullable TEXT tombstone, added in v2 |

### habit_logs
| Column | Type / rule |
|---|---|
| id | INTEGER primary key autoincrement |
| habit_id | INTEGER FK habits, deletion RESTRICT |
| date | TEXT YYYY-MM-DD local date key |
| is_done | INTEGER boolean check |
| completed_at | nullable TEXT ISO timestamp; required only when done |

Unique `(habit_id,date)` prevents duplicate daily entries. `setDone` updates an existing row inside a transaction. Repeated setting to done preserves its original completion timestamp; unchecking sets it to null. No log means not done when a habit was scheduled. Past not-done records are displayed as missed; today's are pending. Future writes are rejected.

### habit_revisions (v2 extension)
Composite primary key `(habit_id,effective_from)`. Fields: habit_id FK, effective_from local date, title, category_id FK, frequency, color, icon, is_active. Lookup chooses the latest revision on or before the queried date. No earlier revision means the habit did not yet exist. Same-day revisions are updated, not duplicated.

## Relationships
```text
categories 1 ─── N habits 1 ─── N habit_logs
     │               │
     └──── N habit_revisions N ─┘
```

Indexes: logs(date), habits(category_id), revisions composite primary key. The log unique constraint also indexes per-habit/date access.

## Transactions
- Save habit and revision atomically.
- Archive/restore/delete and revision atomically.
- Validate schedule then insert/update daily log atomically.
- Read all snapshot tables consistently.

Categories can be edited. Deletion is only permitted when there are no current or historical references. Referenced categories are never silently reassigned. A UI error explains why deletion is blocked.

## Migration strategy
Creation builds the v1 baseline, applies the v1→v2 migration, then seeds only five categories. Upgrade adds deleted_at and creates/backfills revisions without deleting habits or logs. For a legacy v1 database the original creation date/current values are the best available baseline: old unrecorded frequency changes cannot be reconstructed. A dedicated migration test fixture is authored.

Future versions must add explicit ordered `if (oldVersion < N)` migrations and increment the schema version. Never solve production migration issues by dropping the database. Back up real data before experimenting locally. No downgrade/destructive fallback or permanent purge is provided.

## Retention and metrics
Deletion hides a habit rather than physically deleting its row; logs remain accessible from history, and all-time completions continue counting them. Today's uncompleted opportunity can disappear after today's archive/delete, by explicit last-revision semantics. Earlier days are stable. Restored habits resume with a new effective-dated active revision. Settings/quote cache are stored separately in SharedPreferences, not in SQLite.
