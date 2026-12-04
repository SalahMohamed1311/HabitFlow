# Test plan and execution record

## Status
**All tests are authored but UNEXECUTED.** No analyzer, compiler, unit/widget/integration runner, simulator or device was used by the authoring agent. Leave result fields blank until you execute them. A source inspection is not a passing test result.

## Authored automated suites
| File | Intended coverage | Status |
|---|---|---|
| test/models_test.dart | Serialization, malformed quote fields, date overflow | Not run |
| test/statistics_engine_test.dart | Zero denominator, weighted periods, streak breaks, weekdays, history revisions, milestones | Not run |
| test/database_test.dart | Schema, foreign keys, CRUD, unique logs, archive/restore, soft-delete, invalid dates | Not run |
| test/migration_test.dart | Existing v1 record/log retained after upgrade | Not run |
| test/quote_service_test.dart | Mocked successful parsing/cache, HTTP/JSON/network failure | Not run |
| test/screens_test.dart | Onboarding skip persistence and actual progress-card display | Not run |

No notification-platform integration test is claimed. No full end-to-end app navigation test is claimed. Additional widget tests for form submission, errors, theme switching and navigation would further improve regression coverage after the first local build.

## Local owner workflow
In your generated/copied Flutter project, resolve dependencies, then run static analysis and the tests. Fix and document SDK/plugin API issues if reported. Keep the actual output and dependency lockfile. Do not edit this status to passing unless you observed a passing run.

## Manual test cases
| ID | Steps | Expected behavior | Actual / device / date |
|---|---|---|---|
| M01 | Fresh install; swipe, skip/finish; relaunch | Introduction only until completed | Not run |
| M02 | Submit blank title/no category | Inline validation; no insert | Not run |
| M03 | Create habit with all fields | List and DB reflect data after restart | Not run |
| M04 | Edit title/frequency/reminder | Current settings update, earlier-day history stable | Not run |
| M05 | Toggle done twice; restart | Counts/log state correct, one daily row | Not run |
| M06 | Search mixed case, apply filters | Only matching records visible | Not run |
| M07 | Select earlier date; correct a missed record | Actual historical data/statistics recalculate | Not run |
| M08 | Archive; restore from Settings | Active list changes; history retained | Not run |
| M09 | Cancel then confirm delete | Cancel no effect; confirm hides habit, history remains | Not run |
| M10 | Create/edit category; duplicate name | Saved on success; error on duplicate | Not run |
| M11 | Delete referenced category | Prevented; history remains intact | Not run |
| M12 | Toggle theme; kill/relaunch app | Persisted selection restored | Not run |
| M13 | Deny/grant OS notifications | Honest permission message and setting behavior | Not run |
| M14 | Near-future reminder, background; edit/delete | Observe actual delivery; stale schedules removed | Not run |
| M15 | More than 60 weekday requests | Warning, no pending reminders, habits still saved | Not run |
| M16 | Airplane mode / API error | Saved or fallback quote; CRUD still usable | Not run |
| M17 | Build 3-/7-day history and 10 completions | Matching milestones and chart values | Not run |
| M18 | Midnight open-app and background resume | Today changes; fresh daily opportunities/quote | Not run |
| M19 | DST boundary/timezone change and resume | Local calendar keys unchanged; schedules resynced | Not run |
| M20 | Small phone, landscape/tablet, large text, dark mode | Scrollable content; legible controls; no overflow | Not run |
| M21 | Reboot Android, battery saver, Focus on iOS | Document actual OS delivery constraints | Not run |

Use a spare local test installation to enter/correct historical data; never manufacture evidence from a UI mockup. Because the app does not create opportunities before habit creation, build meaningful multi-day evidence with real use or a separately documented development fixture. Do not present fixtures as real user activity.

## Result record template
- Git revision / delivery version:
- Flutter/Dart and resolved dependency versions:
- macOS/Xcode/Java/Android SDK versions:
- Device and OS:
- Test command or manual case:
- Observed output:
- Pass/fail and issue reference:
- Screenshot/log path:
- Verification date / tester:
