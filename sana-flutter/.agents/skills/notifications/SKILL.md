---
name: notifications
description: Use when a Flutter app needs local notifications, scheduled reminders, or permission handling (notifications, exact alarms, battery optimization) on Android.
---

# Local Notifications

## Overview

One shared notification service in `core/services/notifications/`, one rule set for every feature that posts or schedules notifications, and a permission flow that never stonewalls the user. Features keep their own budgets and records; they never touch the plugin directly.

Core principle: **the system renders the notification, the app only supplies content and identity.** The app theme has no effect on the notification's look, so design one neutral identity that works in light and dark phones.

## Architecture

```
lib/core/services/notifications/
  notification_service.dart        # the port + NotificationChannel value type
  local_notification_service.dart  # flutter_local_notifications implementation
test/helpers/fake_notification_service.dart
```

Port (keep it feature-agnostic; no adhkar/tasbih/prayer words in core):

```dart
abstract interface class NotificationService {
  Future<void> ensureInitialized();
  Future<bool> areEnabled();
  Future<bool> requestPermission();
  Future<void> openNotificationSettings();
  Future<bool> canScheduleExactAlarms();
  Future<bool> requestExactAlarms();
  Future<bool> isBatteryOptimizationExempt();
  Future<void> requestBatteryOptimizationExemption();
  Future<void> scheduleWeekly({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required Set<int> weekdays, // DateTime.weekday, 1..7
    required String payload,
    required String title,
    required String body,
  });
  Future<void> scheduleDaily({
    required NotificationChannel channel,
    required int notificationId,
    required int minutesOfDay,
    required String payload,
    required String title,
    required String body,
  });
  Future<void> scheduleOnce({
    required NotificationChannel channel,
    required int notificationId,
    required DateTime scheduledAt,
    required String payload,
    required String title,
    required String body,
  });
  Future<void> cancelExact(int notificationId);
  Future<void> cancel(int notificationId);
  Stream<String?> get taps;
  String? get launchPayload;
}

class NotificationChannel {
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
  });
  final String id;
  final String name;        // user-visible, from the feature's l10n
  final String description; // user-visible, from the feature's l10n
}
```

Rules:
- Channel id is technical and per feature (`adhkar_reminders`); its name and description are user-visible and come from the feature's ARB through `NotificationChannel`. Core carries no feature copy.
- Each reminder owns a block of seven notification ids (one per weekday), so base ids are assigned in steps of eight and never reused after a delete.
- Schedule with one `zonedSchedule` per selected weekday, `matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime`, `AndroidScheduleMode.exactAllowWhileIdle`.
- Compute the next occurrence from calendar fields (`TZDateTime` with `day + i`), never by adding `Duration(days: 1)` across DST.

## Permission state machine

Track three states per precondition, and re-check on every resume:

| State | UI |
|---|---|
| Granted | the feature content |
| Asked once, still denied | reason + **Allow** action (system may ask again) |
| Final denial (second request returned false) | reason + **Open settings** action only; hide Allow |

- The first surface while anything is missing is **guidance only, with no Save action in the header**. The feature sheet opens after every precondition is satisfied.
- Ask notifications first, then exact alarms, then battery optimization. One step at a time; never show the battery step while notifications are denied.
- `requestNotificationsPermission()` returns false both for a plain denial and for the final one. Track "already asked" yourself; a false result after an earlier ask is the final denial.
- Return from system settings: `AppLifecycleListener(onResume: ...)` re-checks. A battery dialog does not pause the app, so re-check on every resume and emit only when something changed. Close the guidance sheet automatically once unblocked.
- Always offer removal of an existing reminder while permission is denied.

## Notification identity (Android)

- **Never use the launcher icon as the notification icon.** Android treats the small icon as a monochrome silhouette and tints it itself; a colored launcher icon renders as the odd white box / colored blob people complain about.
- Generate a white silhouette from the app's logo mark at `drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_notification.png` (24/36/48/72/96 dp, transparent background, ~10% margin).
- Pass it in `AndroidInitializationSettings('ic_notification')`.
- Do **not** promise theme-matched notification colors: the system owns the background in the status bar and in the history. What the app controls is the text, the channel name/description, the icon accent `color`, and an optional `largeIcon`.
- Keep title and body short and personal, mention the feature/category name, and keep them in ARB.

## Platforms (Android / iOS / both)

The port is platform-neutral; the implementation branches on `defaultTargetPlatform`:

- **Android** (the reference project ships Android only): everything above applies, including exact alarms and battery optimization.
- **iOS** (only if the app ships it): request permissions through `DarwinInitializationSettings` + `IOSFlutterLocalNotificationsPlugin.requestPermissions(alert, badge, sound)`; `canScheduleExactAlarms`, `requestExactAlarms`, battery exemption and `openNotificationSettings` return true/no-op or use the iOS settings URL; scheduled notifications are capped (64 pending). The AppDelegate setup from the plugin README is required.
- Decide per app which platform(s) ship (project.md "Platforms shipped") and keep the other branch a harmless no-op with tests using the fake.

## Android setup (all ask-first with the owner)

- `AndroidManifest.xml`: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM` (user-granted; prefer it over store-audited `USE_EXACT_ALARM`), `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` if you launch the request dialog, plus the plugin's `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` (with the boot/package-replaced intent filter).
- `android/app/build.gradle.kts`: `compileSdk` per the plugin's README, `isCoreLibraryDesugaringEnabled = true`, `multiDexEnabled = true`, and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:...")`.
- Battery exemption has no plugin API: a `MethodChannel` in `MainActivity.kt` calls `PowerManager.isIgnoringBatteryOptimizations(packageName)` and starts `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` with the package uri.
- Initialize `timezone` from `FlutterTimezone.getLocalTimezone()` once, inside `ensureInitialized()`.

## Persistence rules (feature side)

- Save the record **before** scheduling; if scheduling fails, restore the previous payload and re-schedule the previous notifications (or drop the new record and cancel it). Never leave a record without a schedule.
- Delete the record **before** cancelling; a failed delete leaves the schedule untouched.
- Deleting the owning category removes its reminders for good; restoring the category never brings them back.
- Enforce the feature budget (e.g. five categories) in the domain and in `canSave`; show the limit message instead of silently keeping Save disabled.
- Tolerant JSON decode: skip one bad record, keep the rest, and never overwrite a corrupt payload until the next successful write.
- Share the permission flags: fetch permission, exact alarms, and battery exemption in one record and map each cubit's state onto it; do not re-fetch the trio in every cubit method.
- One reminder opener per feature: the permission gate, the sheet, and save/pop live in one helper reused by the screen and any home entry; callers own only the preload and the volume cover.
- A daily reminder with a same-day follow-up reserves a second fixed id; arm the follow-up only inside the same day and cancel it when the app opens in its window.

## Testing

- Pure logic (next occurrence, weekday slots, budget, JSON) in unit tests.
- A `FakeNotificationService` (records scheduled/cancelled, configurable failures) for cubit tests: store-then-schedule, rollback, delete-then-cancel.
- Widget tests for the sheet: empty time until picked, Save disabled while invalid or unchanged, 200% text scale, tap-target guideline, permission-denied guidance with removal still available.
- One device integration test: open the sheet, toggle a day, discard; then exercise the real service (schedule, cancel) and clean up after itself. Run it once the phone is connected.

## Navigation from a notification (closed, open, locked)

- **Payload is the contract:** `feature/<id>` (e.g. `adhkar/morning_evening`). One parser owns it (`categoryKeyFrom(payload)` style) and returns null for foreign payloads.
- **Cold start (app closed, phone locked or not):** after `ensureInitialized()`, read `launchPayload` and route to the feature screen. Wire this from `main()` after DI initialization, never inside a global router constructor (widget tests would then touch plugins).
- **Running app:** listen to the `taps` stream and route the same way.
- **Back must always work:** a screen opened directly from a notification has *nothing beneath it* in the stack, so a plain `pop()` throws `GoError: There is nothing to pop`. Every pop path of such a screen (exit, completion, delete) goes through `popOrHome()`: pop when possible, otherwise `go('/')`. This was a real bug in the reference project.
- The tap callback runs when the app resumes; never assume the app was in the foreground or that a keyboard/route state exists.

## Common mistakes

| Mistake | Fix |
|---|---|
| Launcher icon as the small icon | Monochrome `ic_notification` silhouette |
| Promising colors that follow the app theme | The system renders it; control only text, icon tint, largeIcon |
| Showing the battery step while notifications are denied | Sequential steps: notifications → exact alarms → battery |
| Keeping "Allow" after the final denial | Hide it; show "Open settings" |
| Popping a reader opened from a notification with plain `pop` | Fall back to the home route when there is nothing to pop |
| Re-checking only after the intent returns | Re-check on resume; the battery dialog never pauses the app |
| Scheduling before persisting | Persist first, then schedule, with rollback |
| One notification id per reminder | Seven weekday slots from one base id |
