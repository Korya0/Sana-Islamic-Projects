# Plan P4: Reminders

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 4 lines 104-114; Part 5 lines 131-140 (validation, forms, feedback, permissions).
> **Status:** Approved by developer 2026-12-17 (Gate 2, decisions D1-D6 as proposed, and the notification service confirmed as the central `core/services/notifications`). Execution starts after the open questions below are answered. No code before that.
> **Goal:** Any azkar category (custom or built-in; the combined morning/evening with two schedules) can carry a reminder: a time, repeating weekdays, a saved record and a scheduled local notification, within a five-category budget, with one shared permission flow for the whole app.

## Needs first
- **Packages (ask-first, verified on pub.dev 2026-12-17):** `flutter_local_notifications` (latest 23.2.0; requires Flutter >= 3.44 — the project pins 3.47.4, OK), `flutter_timezone` 5.1.1 (device time zone); `timezone` arrives with flutter_local_notifications. **No `permission_handler`**: the plugin's Android implementation exposes `requestNotificationsPermission()` and `requestExactAlarmsPermission()`.
- **Android native config (ask-first):** compileSdk 37 override, core-library desugaring + multidex, `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` + `SCHEDULE_EXACT_ALARM` permissions, and the plugin's scheduled-notification receivers in `AndroidManifest.xml`. Current project: AGP 9.1.0, Gradle 9.3.1, Java 17 (plugin asks AGP >= 9.1.1 "to err on the safe side"; decide in D1).
- **No shared notification service exists in core yet** (spec line 114: rules "to be specified for this app") — task 1 builds it and D2 fixes its rules.

## Owns
Reminder slices under `lib/features/adhkar/{domain,data,presentation}/**` (schedule model, store, cubit, sheet) and the shared notification service in `core/services/notifications/`. Shared-file edits (router, DI, ARB, storage keys, Android files) are listed under Handed to integration.

## Reuse strategy
- Storage mirrors the custom azkar store: one `LocalStorage` key, tolerant read (corrupt payload → empty defaults, payload kept until the next successful write), `Result` writes.
- The sheet mirrors proven form patterns: header with text Save (valid + changed only), weekday chips like tasbeeh presets, `PopScope` discard confirmation, in-flight guard.
- The reader's three-dot menu already hosts category actions (P3); the reminder entry joins it. The five-category budget is a domain rule, not UI state.

## Review Focus (spec-implied failure modes, most likely first)
- Notification permission denied (or revoked later) while the sheet is open → the reminder can still be removed, the sheet keeps its header, and every action rechecks the state instead of trusting the old one (lines 107, 112-113).
- Schedule failure after the record was saved → no reminder without a schedule and no orphan notification: the previous reminder is restored, or the new one is dropped and cancelled (line 109).
- Delete failure → the notification schedule is untouched and the record stays (line 110).
- Combined morning/evening → two schedules (morning and evening) but one slot of the five; deleting either schedule never frees two slots (lines 104, 106).
- Device reboot / time-zone change → the boot receiver reschedules saved reminders and a stale schedule never fires twice (line 114 shared rules).
- Exact alarms unavailable on Android 14+ → the guidance appears in the same permission surface and its action requests then rechecks (line 113).

## Decisions needed at Gate 2
- **D1 — Package stack and native config (recommended: flutter_local_notifications 23.2.0 + flutter_timezone 5.1.1; compileSdk 37; keep AGP 9.1.0 unless the build complains).** The plugin's own permission APIs replace permission_handler. Alternative: an older plugin major that fits the current compileSdk.
- **D2 — Shared notification service and its rules.** `NotificationService` in `core/services/notifications/` owns init, the channel(s), permission check/request (notifications, exact alarms, battery-optimization guidance), scheduling/cancelling and tap payload routing. Rules to write down for the app: one channel per feature (`adhkar_reminders`), payload = feature route, tap opens the reader of that category, foreground notifications follow the plugin defaults. Battery guidance opens the system settings page (no extra package).
- **D3 — Reminder storage shape.** Single key `adhkar_reminders` in the existing box: `{ "records": [ { "categoryKey": "...", "notificationId": 1001, "time": "07:30", "weekdays": [1,2,3,4,5,6,7], "variant": "morning|evening|null" } ] }`. Morning/evening = two records with the same `categoryKey` and different `variant`, counted once for the budget. `notificationId` = max existing + 1 (never reused after delete within the session counter persisted in the payload).
- **D4 — Entry point (recommended: «التذكير» item in the reader's three-dot menu, next to settings/edit).** Alternative: a bell on the home category card. The spec ties reminders to a category, and the reader menu is the established category surface.
- **D5 — Sheet layout (fixed by the spec, line 111):** one row with three sections (centered unboxed clock icon; start-aligned column with the time label + selected time; the time picker action), weekday chips in 4+3 rows Saturday-first, all seven selected by default for a new reminder, editing preserves the saved set, Save in the header enabled only when valid and changed.
- **D6 — Budget UX at the limit (recommended: the reminder entry stays visible; the sheet shows a clear message that five categories already have reminders, with the remove action still available).** Alternative: hide the entry when the budget is full and the category has no reminder.

## Gate 2 answers (developer, 2026-12-17)
- Default time for a new reminder is **empty** until the user picks it (the time action is the only source).
- Every Save is disabled while the data is invalid **or unchanged** (header rule, D5).
- Morning/evening: **one sheet** that repeats the schedule row (and weekday chips) per variant: one time for morning and one for evening.
- Tapping the notification opens the **reader** for that category, from a cold start (app closed) or while running.
- Deleting a category removes its reminders for good; restoring never brings them back.

## Key interfaces (locked by this plan)
- Domain: `ReminderRecord { String categoryKey; int notificationId; int minutesOfDay; Set<int> weekdays; ReminderVariant? variant; }` with `bool get repeatEveryDay`; `RemindersData { List<ReminderRecord> records; int nextNotificationId; }`; `RemindersValidators` (time required, at least one weekday).
- Repository: `RemindersRepository.read()` → `Future<RemindersData>` (empty defaults on corrupt data) and `write(data)` → `Future<Result<void>>`; budget helpers live in the domain (`canAdd(categoryKey)`, morning/evening counts once).
- Core: `NotificationService` with `ensureInitialized()`, `Future<NotificationPermissionState> checkPermission()`, `requestPermission()`, `requestExactAlarms()`, `Future<bool> isBatteryOptimizationExempt()` / `openBatterySettings()`, `scheduleWeekly({required int id, required int minutesOfDay, required Set<int> weekdays, required String payload, required String title, required String body})`, `cancel(int id)`, `Stream<String?> taps`.
- Cubit: `ReminderCubit` loads the record for a category (or a new draft), tracks the draft time/weekdays, `canSave` (valid + changed), `save()` = store record → schedule (on failure roll back: restore previous record or drop+cancel) and `remove()` = delete record → cancel (on failure keep the record); `Result` outcomes drive the sheet's messages.
- Sheet states: editing, permission-needed, permission-denied, error (all under the same header, per lines 112-113).

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | `NotificationService` in core: interface + flutter_local_notifications/timezone impl + fake; channel `adhkar_reminders`, init, permission check/request (notifications + exact alarms), battery-exemption check + settings opener, weekly scheduling/cancel, tap payload stream; timezone set from the device | Lines 113-114 shared rules | `flutter test test/core` with the fake + plugin channel mocks | M |
| 2 | Domain: `ReminderRecord`/`RemindersData`, weekday helpers (Saturday-first list, mask), `RemindersValidators`, budget rules (max five categories, morning/evening counts once with two records) + `AdhkarLimits.reminderCategoryMax = 5` | Lines 104-106 | `flutter test test/features/adhkar/domain` | S |
| 3 | Data: JSON model + `RemindersRepositoryImpl` over `LocalStorage` (tolerant read, corrupt payload preserved, `Result` writes, stable notification ids) + fake | Lines 109-110 persistence half | `flutter test test/features/adhkar/data` | M |
| 4 | `ReminderCubit`: load draft/record, time + weekday edits, `canSave`, `save()` (store before schedule, rollback both ways), `remove()` (record before cancel, failed delete keeps the schedule), permission states surfaced as sheet state | Lines 107-110, 113 | `flutter test test/features/adhkar/presentation/cubits` | M |
| 5 | Reminder sheet UI: D5 layout (three-section row, 4+3 chips Saturday-first, header Save), permission/denied/error content under the header, remove action available while denied, battery/exact-alarm guidance actions, discard confirmation | Lines 111-113 | `flutter test test/features/adhkar/presentation` including a 2.0-scale pump and tap-target guideline | M |
| 6 | Category interplay: deleting a category cancels its reminders; restoring a built-in keeps them | Line 108 | `flutter test test/features/adhkar` | S |
| 7 | Wiring: reader menu entry, router, DI, storage key, ARB keys (+ gen-l10n); Android: compileSdk/desugaring/manifest receivers and permissions (separate ask-first step before the device run) | Enables Part 4 in the running app | `flutter analyze` + `flutter test` | M |
| 8 | Integration test on the device: set a reminder (permission grant) → it is stored and scheduled → edit time → remove → cancel; boot reschedule spot-check | Lines 104-110 subset | `flutter test integration_test/adhkar_reminders_test.dart -d <device>` | M |

## Checkpoint
- C8 (after task 7): `flutter run` → open a category → three-dot → «التذكير» → set time + weekdays → Save → permission prompt → reminder stored and scheduled (verify with a pending-notifications dump); deny the permission → the sheet still lets you remove it; fill five categories → a sixth is blocked with a message; delete a category → its reminders are gone.
- C9 (after task 8 + full `flutter test`): P4 ready for the independent code review; the developer marks spec boxes.

## Handed to integration
- `storage_keys.dart`: `adhkar_reminders`. `adhkar_di.dart`: reminders repository, `NotificationService`, `ReminderCubit` factory. `adhkar_router.dart`: the reader menu entry and the reminder sheet. `app_ar.arb`: reminder labels, weekday names, permission/denied/error copy, budget message (+ gen-l10n). Android: `AndroidManifest.xml`, `android/app/build.gradle.kts`. `pubspec.yaml`: the two packages.

## Risks
- Native configuration is the biggest unknown (manifest receivers, exact-alarm permission policy, boot rescheduling) and touches ask-first files; it is isolated in task 7 for that reason.
- Exact alarms on Android 14+ are policy-sensitive; `SCHEDULE_EXACT_ALARM` (user-granted) is chosen over `USE_EXACT_ALARM` (store-audited).
- Time-zone/DST shifts can drift a weekly schedule; the shared rules pin "reschedule on timezone change" only if the plugin exposes it cleanly.
- The five-category budget must stay in adhkar while the service stays generic in core (spec line 114) — no budget logic may leak into `NotificationService`.
- Permission checks are asynchronous and can change while the sheet is open; every action rechecks before acting (line 113).
