# Plan P3: Daily reminder notification

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 5 lines 75–86; Part 6 line 94 (strings/RTL)
> **Approved by developer:** 2026-12-19

## Needs first
- [ ] Developer approves this phase plan (Gate 2).
- [x] No new package: reuse `flutter_local_notifications`, `timezone`, the shared `NotificationService`, and the existing Android permissions/receiver.
- [ ] Stop for approval if the scheduling spike finds that a native or `android/` edit is required.

## Spike result (2026-12-19)
`flutter_local_notifications` 23.2.0 supports `zonedSchedule` with `matchDateTimeComponents: DateTimeComponents.time` for the daily main reminder, and the same call without a match for a one-shot follow-up. No native or `android/` edit is needed. Exact ids: main `900000`, follow-up `900001`, both cancelled with `cancelExact`. The follow-up is re-armed on app open: before the main time → today at T+2h; between the main time and T+2h → none (opening the app is what the follow-up skips); after T+2h → tomorrow at T+2h.

## Resolved design (approve with this plan)
- One tasbih reminder, not one per category. Its settings live under a new `tasbeehReminder` storage key: `enabled`, `minutesOfDay` (default 12:00 = 720), and `manualOff`.
- Auto-enable on opening the tasbih screen only when notification permission is granted and `manualOff` is false. Turning the switch off sets `manualOff`; turning it on clears it. Permission denied keeps it off and opens the same guidance sheet as adhkar reminders.
- Daily main notification at the saved time with `matchDateTimeComponents.time`, payload `tasbeeh/reminder`. The 2-hour follow-up is armed for the same day and cancelled when the app resumes; it never fires if the user opened the app after the first reminder.
- Both notifications use the existing channel stack; taps route to the tasbih screen. Turning the reminder off cancels every pending tasbih notification; boot rescheduling stays with the plugin receiver.
- Settings UI: the tasbeeh options sheet has a «التذكير» entry. It shows the permission guidance first when needed, then a reminder sheet with a «تذكير يومي» switch, a time row, and a header Save enabled only when the draft changed.

## Owns
`lib/core/services/notifications/notification_service.dart` + `local_notification_service.dart` (+ tests), new reminder domain/data/cubit under `lib/features/adhkar/` (settings entity, repository, model, `TasbeehReminderCubit`), reusable permission-guidance pieces extracted from `presentation/widgets/reminder/reminder_sheet.dart` + `presentation/cubits/reminder/reminder_cubit.dart`, `presentation/widgets/settings/adhkar_settings_sheet.dart` (optional tasbih reminder section), `presentation/views/tasbeeh_view.dart`, `lib/core/router/features/adhkar_router.dart`, `lib/core/di/features/adhkar_di.dart`, `lib/core/l10n/app_ar.arb` + generated l10n, and matching tests/helpers.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Spike the plugin's daily `DateTimeComponents.time` schedule and same-day one-shot follow-up; record the exact id/cancel/re-arm strategy in this plan | Part 5 lines 79–81 | manual note + existing notification tests | S |
| 2 | Extend `NotificationService` with daily and one-shot scheduling plus exact cancellation; implement in `LocalNotificationService`; update the fake | Part 5 lines 79–85 | `flutter test test/core/services/notifications/ test/helpers/` | M |
| 3 | Add `TasbeehReminderSettings` entity + tolerant model + repository + storage key (default off, 12:00, manual-off rules) | Part 5 lines 75–77, 85 | `flutter test test/features/adhkar/domain/entities/ test/features/adhkar/data/` | M |
| 4 | Extract the shared permission-guidance sheet from the adhkar reminder flow without changing its behavior | Part 5 line 86 | `flutter test test/features/adhkar/presentation/widgets/reminder/` | M |
| 5 | Add `TasbeehReminderCubit`: load, toggle, time change, permission request, auto-enable-on-open, schedule/cancel main + follow-up, resume cancellation; failure keeps the saved state | Part 5 lines 75–82, 85–86 | `flutter test test/features/adhkar/presentation/cubits/tasbeeh_reminder_cubit_test.dart` | M |
| 6 | Wire DI and routing: payload `tasbeeh/reminder` opens the tasbeeh screen from open/background/closed states | Part 5 line 82 | `flutter test test/core/router/ test/features/adhkar/presentation/` | M |
| 7 | Add the «التذكير» entry to the options sheet and the reminder sheet (switch + time + header Save) with permission/denied states | Part 5 lines 75, 77 | `flutter test test/features/adhkar/presentation/views/tasbeeh_view_test.dart` | M |
| 8 | Hook `TasbeehView` open auto-enable and the app-resume follow-up cancel; add Arabic keys and regenerate l10n | Part 5 lines 76, 81, 85 | `flutter test test/features/adhkar/presentation/views/tasbeeh_view_test.dart` + `flutter gen-l10n` | M |

## Checkpoint
After task 8: `dart format .` + `flutter analyze` + full `flutter test`, then the developer verifies on a device:
1. First open with no permission: the switch is off; trying it on shows the permission sheet.
2. Grant permission, reopen the tasbih screen: the switch turns on at 12:00 with no extra step; change the time and it stays.
3. Turn it off manually, reopen: it stays off.
4. Set a near time: the reminder fires with the tasbih wording; tapping it opens the tasbih screen.
5. A follow-up fires about 2h later only if the app was not opened; opening the app after the first reminder cancels it.
6. Restart the device: the daily reminder is still scheduled (plugin boot receiver).

## Handed to the integration phase
- `NotificationService` gains daily/one-shot methods; adhkar weekly reminders must keep their existing ids and behavior.
- ARB adds the tasbih reminder block; P4 audits it.
- P4 owns the cross-phase journey that joins the reminder with goal counting and notification-tap routing.
