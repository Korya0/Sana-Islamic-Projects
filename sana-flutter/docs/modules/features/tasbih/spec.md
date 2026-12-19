# Spec: Tasbih enhancements

> **Status:** Draft
> **Created:** 2026-12-19
> **Approval:** Approved by the developer on 2026-12-19 (all requirements and assumptions confirmed); Status moves to `In progress` only when implementation starts.
> **Note:** Derived in requirements Explore mode from the reference page salawatcounter.com (`arabic.html`, supplied by the developer on 2026-12-19) and the decisions recorded in `docs/modules/features/tasbih/discovery.md`. This spec builds on Adhkar spec Part 2 (Tasbeeh); that spec stays in force except where visibly amended on 2026-12-19. Implementation stays inside `lib/features/adhkar`. All requirements start unchecked and are compared against the code later.

## Goal
Let users count tasbeeh without the old four-digit ceiling — up to 999,999,999 with compact display of big numbers — set and follow a single daily goal across all tasbeeh items with today/best-day/streak stats and a fresh round after each completion, confirm before clearing a counter, start from three name-only free presets led by salawat, and turn on an optional daily reminder notification — all locally, offline, with no account.

**Domain layer for this feature:** yes (extends the existing Adhkar domain; counts, target values, daily goal, daily stats, and round state persist locally)

---

## Part 1: Large number limit and compact display

### Numeric limit
- [ ] The user can set an adhkar reading target, a tasbeeh target, and the daily goal from 1 to 999,999,999 (9 digits).
- [ ] A tasbeeh counter keeps counting up to 999,999,999; taps at that maximum stop increasing the count.
- [ ] Number input fields accept at most 9 digits and reject zero or values above 999,999,999; the error message states the allowed range using the shared maximum.
- [ ] Saved counts and targets above the old 9999 limit load as stored; only values above 999,999,999 are clamped to the maximum, and corrupted payloads keep the existing fallback behavior.
- [ ] Existing saved counts and targets (within the old limit) load unchanged after the change.
- [ ] In the adhkar reading screen, completing an item's target still moves automatically to the next incomplete item; when the user goes back to a completed item and taps its counter, the count keeps increasing above the target instead of being blocked. **Amended 2026-12-19 (developer):** once the count exceeds the target, the completion check stays visible but faded and the actual count is shown over it (compact above 1,000 with the full value for screen readers), continuing up to the shared cap.

### Compact display
- [ ] Numbers inside circular counters (tasbeeh counter, adhkar reading counter, home gauge, goal ring, goal line and stats) show the full value below 1,000.
- [ ] From 1,000, values show compactly in Arabic digits: thousands as «١٢٫٣ ألف» (up to 999,999) and millions as «١٫٢ مليون» (up to 999,999,999), with at most one decimal and no trailing «٫٠»; rounding up to the next unit boundary uses the next unit.
- [ ] Screen-reader labels for these numbers expose the full un-abbreviated value, never the compact form.
- [ ] The compact format is provided by one shared core number-text widget used by every numeric display covered above.
- [ ] No counter or statistic text overflows or clips at any supported value or text scale.

---

## Part 2: Daily goal and stats

### Daily goal
- [ ] The tasbeeh screen shows a daily goal card with a title, a «current / target» line, a horizontal progress bar, and a progress ring.
- [ ] The goal is global across all tasbeeh items: every increment on any tasbeeh item adds 1 to today's count, every decrement subtracts 1 (never below 0), and a reset (manual or new-round) does not change today's count.
- [ ] The default goal is 100; the user can edit it (range 1 to 999,999,999) from the goal card, and the goal survives app restart.
- [ ] Reaching the goal shows an in-app congratulation dialog (no system notification) whose message says a new round will begin, with a close icon in its header and one primary action «جولة جديدة».
- [ ] Taps are never blocked after the goal is reached: whether the dialog stays open or is closed with its header close icon, each tap keeps increasing the count and may exceed the goal.
- [ ] Pressing «جولة جديدة» resets the active tasbeeh item's counter to 0 and restarts round progress from 0 toward the same goal while today's count and stats stay unchanged; closing the dialog with the header close icon leaves the counter as it is.
- [ ] The congratulation dialog appears once each time a round reaches the goal; it appears again only after a new round is started and reaches the goal.
- [ ] The home saved-tasbeeh card shows a compact indicator of today's count against the daily goal.

### Stats
- [ ] A three-item stats row shows today's count, best day, and consecutive days (streak).
- [ ] Best day records the highest daily count reached on any day and never decreases when a day ends.
- [ ] Streak increases by one on the first counted tap of a new day when the previous day had a count, and resets to zero on the first counted tap of a day when the previous day had no count.
- [ ] Day rollover uses the device's local date and applies while the app stays open without a restart, after returning from the background, and on the next count or goal read after midnight.
- [ ] The daily goal, today's count, best day, and streak survive app restart and are stored on the device only (no sync or backup).

---

## Part 3: Reset confirmation

- [ ] Pressing reset on the adhkar reading counter opens a confirmation dialog before clearing; cancelling leaves the count unchanged.
- [ ] Pressing reset on the tasbeeh counter opens a confirmation dialog before clearing; cancelling leaves the count unchanged.
- [ ] Pressing decrement stays immediate with no confirmation and opens no dialog.
- [ ] Confirming reset clears the active counter to zero and does not change today's count or stats.
- [ ] The confirmation dialog shows a clear question about clearing the counter and two actions: confirm reset and cancel.

---

## Part 4: Presets

- [ ] The three preset chips show the name only with no «33» beneath them, both on the home tasbeeh section and on the tasbeeh screen: «اللهم صلِّ على محمد»، «أستغفر الله»، «الحمد لله».
- [ ] Selecting a preset creates a tasbeeh item with no target (free counting up to 999,999,999) and selects it; selecting the text of an already saved item selects that existing item instead of creating a duplicate.
- [ ] A saved preset item can be edited freely, including setting a target, and deleted like any saved item; already saved items keep their existing targets.

---

## Part 5: Daily reminder notification

- [ ] The tasbeeh settings include a «تذكير يومي» switch plus a reminder-time row (default time 12:00 noon; the user can change it freely at any time); the switch stays off by default until notification permission is granted.
- [ ] When notification permission is already granted (whether granted earlier from adhkar reminders or from the tasbih permission sheet) and the user opens the tasbih screen, the reminder turns on automatically at the saved time (12:00 noon if never changed), with no extra setup step; if the user turned the switch off manually, it stays off and is not auto-enabled again.
- [ ] While notification permission is not granted, the reminder is off; turning it on shows the same notification-permission bottom sheet used by adhkar reminders, and the sheet reappears whenever the user tries again without permission.
- [ ] Once notification permission is granted, the reminder schedules a local daily notification at the chosen time every day automatically, with no weekday selection and no additional permission prompt or sheet.
- [ ] The daily reminder fires every day at the chosen time whether the app is open, in the background, or closed, and whether or not today's goal is already reached.
- [ ] If the user does not open the app after the first reminder of the day, one follow-up reminder is sent about 2 hours later on the same day (only one follow-up per day, skipped if it would fall outside the same day).
- [ ] Opening the app after the first reminder of the day before the follow-up time cancels that day's follow-up.
- [ ] Tapping either reminder opens the tasbih screen whether the app is open, in the background, or closed.
- [ ] Reminder wording never names or favours a specific dhikr (no salawat wording): the first reminder says today's tasbih wird is not yet completed (e.g., «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك»), and the follow-up conveys that the wird takes only a few minutes (e.g., «وردك مش هياخد ٣ دقايق — كمّل سبحتك»).
- [ ] Turning the reminder off cancels all pending tasbih reminders; turning it on again reschedules them; reminders are rescheduled after a device reboot like adhkar reminders.
- [ ] Reminder settings and scheduled notifications stay consistent after app restart.
- [ ] The notification-permission logic is reused from the shared adhkar reminder flow (same permission request, denied state, battery-optimization and exact-alarm guidance), not duplicated.

---

## Part 6: Shared behavior

- [ ] Goal, stats, and new-round changes are stored locally with the tasbeeh data and stay consistent after rapid repeated counting and after app restart.
- [ ] A failed local write for a goal or stats change leaves the visible state unchanged and reports an error to the user; a failed counter-tap write keeps the existing silent revert.
- [ ] All new strings (goal card, stats labels, dialog texts, reset confirmation, range message, reminder settings and notification texts) are Arabic and RTL, and all new UI uses the app's existing text styles, spacing tokens, and light/dark themes.
- [ ] New displays stay usable with larger text scale (within the app's central clamp), and animated progress respects the reduce-motion rule.

---

## Part 7: Quality assurance

- [ ] Cubits, repositories, validators, and the compact number formatting are covered by unit tests: new limit accepted/rejected, compact formats per range, day rollover, streak and best-day rules, round transitions, and reset confirmations.
- [ ] Widget tests cover the tasbeeh goal card, stats row, congratulation dialog (stay open, close, «جولة جديدة»), reset confirmation on both reading and tasbeeh screens, name-only preset chips, reminder switch/time row/permission bottom sheet, and the shared compact number widget.
- [ ] Existing tests that assert the old 9999 cap are updated to the shared 999,999,999 maximum; no test is removed, skipped, or weakened.
- [ ] Integration tests cover: counting past 9999, reaching the goal → dialog → close → continue above the goal, «جولة جديدة» resetting the item counter with today's count preserved, reset confirmation cancel and confirm, preset creation as a free item, reminder enable/disable with permission granted and denied, automatic enable on opening with permission already granted, manual off staying off, 2-hour follow-up timing and cancellation, and persistence across restart.
- [ ] Verified across compact screen sizes, orientations, and text scale, including dialogs and sheets, in light and dark themes.
- [ ] Screenshots captured for every changed view and state under `screenshots/tasbih/`.
- [ ] Feature README and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer on 2026-12-19; items marked Later point to `docs/backlog.md`:

- Focus mode (C-04) — the app's counter screen is already minimal.
- Sharing the count / share sheet (C-05) — developer does not want sharing; no `share_plus` package.
- Tap ripple and count bump animation (C-06) — the existing treatment is preferred.
- Dhikr meanings line and 6-preset gallery (C-07) — not wanted.
- Decorative calligraphy font Aref Ruqaa (C-08) — the app's existing fonts are kept.
- Educational content: salawat virtue and benefits, khatmah how-to, FAQ (C-09) — declined.
- Visitor comments (C-10) — not wanted; would need a backend.
- «بناء النور» collective mosque building and donating adhkar (C-11) — not wanted; would need a backend plus religious and financial review.
- Six-language switcher (C-12) — Arabic only for v1.
- Space keyboard shortcut (C-13) — volume buttons already exist; Android only.
- Cloud sync, accounts, or cross-device stats backup — no backend for v1.
- In-app welcome-back message (C-03) — developer: not needed; the home tasbih card is already in front of the user.
- System notifications for goal completion — completion feedback stays in-app (the only notification is the opt-in daily tasbih reminder in Part 5).

## Open Questions
None open — the developer approved the spec on 2026-12-19 and confirmed every assumption:

- **Free-mode counter display (confirmed):** in free mode (no target) the number shown in the tasbeeh counter and the home gauge is the actual count (compact above 999) instead of wrapping to 1000; the ring/dot progress may still wrap at 1000.
- **Goal card and stats placement (confirmed):** the goal card and stats row sit on the tasbeeh screen below the counter area; the home saved-tasbeeh card carries a compact «today / goal» indicator.
- **Goal card edit trigger (confirmed):** a clear «تعديل» action on the goal card opens a small numeric prompt/sheet; the value is validated against 1..999,999,999.
- **Compact rounding (confirmed):** values round half-up to one decimal in the current unit; a value that rounds up to the next unit boundary (e.g., 999,950) shows as «١ مليون».
- **Reminder switch placement (confirmed):** the «تذكير يومي» switch and its time row live in the tasbih settings sheet opened from the tasbih screen's three-dot action.
- **Reminder auto-enable (confirmed):** switch starts off; as soon as the user opens the tasbih screen with notification permission already granted (from adhkar reminders or the tasbih permission sheet), the reminder turns on automatically at the saved/default time with no extra setup step; a manual switch-off stays off (not auto-enabled again). No extra onboarding/setup steps.
- **Reminder daily send (confirmed):** the first reminder fires every day at the chosen time even when today's goal is already reached; only the follow-up depends on the user not opening the app.
- **Follow-up interval (confirmed 2026-12-19, second round):** the single follow-up is sent 2 hours after the first reminder (same local day only; skipped if it would cross midnight). Changed from 4 hours by developer request.
- **Follow-up cancellation (confirmed):** opening the app (returning to foreground) after the first reminder cancels that day's follow-up.
- **Reminder copy (approved 2026-12-19, to add to l10n):** first reminder «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك»; follow-up «وردك مش هياخد ٣ دقايق — كمّل سبحتك». No salawat or specific dhikr wording.

## Decisions (for the future README)
### D-001: Global daily goal across all tasbeeh items
- **Decision:** one daily goal shared by every tasbeeh item; every increment on any item counts toward it.
- **Reason:** matches the reference site and comparable apps; approved by the developer on 2026-12-19.
- **Rejected alternatives:** per-item daily goals; no daily goal.
- **Date:** 2026-12-19 | **Status:** Active

### D-002: New round after reaching the goal
- **Decision:** reaching the goal shows a congratulation dialog; «جولة جديدة» resets only the active item's counter and restarts round progress from 0, while today's count and stats are never reduced; closing the dialog leaves the counter and allows counting above the goal.
- **Reason:** keeps today's count truthful and never blocks counting; developer decision 2026-12-19.
- **Rejected alternatives:** resetting today's count; blocking taps after the goal; auto-reset without asking.
- **Date:** 2026-12-19 | **Status:** Active

### D-003: Shared 999,999,999 cap with compact display
- **Decision:** raise the shared numeric cap from 9999 to 999,999,999 for reading targets, tasbeeh targets and counts, and the daily goal; show big numbers compactly (ألف / مليون) with the full value in the accessibility label; one shared core number widget.
- **Reason:** lets users enter numbers freely without overflow risk (Dart/Hive 64-bit, web-debug safe integer range) and keeps rings readable; developer decision 2026-12-19.
- **Rejected alternatives:** keeping 9999; truly unbounded values; separate caps per feature.
- **Date:** 2026-12-19 | **Status:** Active

### D-004: Reset asks for confirmation in both counters
- **Decision:** reset on the adhkar reading counter and the tasbeeh counter asks for confirmation before clearing; decrement stays immediate.
- **Reason:** protects large counts; developer decision 2026-12-19.
- **Rejected alternatives:** immediate reset (previous Adhkar spec Part 2 rule); confirming every decrement.
- **Date:** 2026-12-19 | **Status:** Active (supersedes the "reset needs no confirmation" line in Adhkar spec Part 2)

### D-005: Presets are name-only and free by default
- **Decision:** the three preset chips show only their name with no «33» beneath; selecting a preset creates an item with no target (free counting to 999,999,999) that remains editable; «سبحان الله» is replaced by «اللهم صلِّ على محمد».
- **Reason:** developer decision 2026-12-19.
- **Rejected alternatives:** keeping 33 beneath each chip; preset items created with a 33 target.
- **Date:** 2026-12-19 | **Status:** Active

### D-006: Opt-in daily tasbih reminder notification
- **Decision:** a «تذكير يومي» switch (in the tasbih settings sheet, off until permission exists) auto-enables with no extra setup as soon as notification permission is granted and the tasbih screen opens (manual off stays off); it schedules a local daily notification at a user-chosen time (default 12:00 noon); without permission, enabling shows the same permission bottom sheet used by adhkar reminders; the reminder fires daily at the chosen time even if today's goal is reached; one follow-up about 2 hours later on the same day is sent only if the user has not opened the app after the first reminder; tapping either reminder opens the tasbih screen; no weekday selection; wording never names a specific dhikr — first reminder «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك», follow-up «وردك مش هياخد ٣ دقايق — كمّل سبحتك»; rescheduled after reboot; the existing notifications stack is reused (no new package).
- **Reason:** brings users back to their tasbih wird without extra setup steps; developer decision 2026-12-19 (follow-up shortened from 4 hours to 2 hours and follow-up copy changed by developer).
- **Rejected alternatives:** an in-app welcome-back message (dropped by developer — the home tasbih card is already in front of the user); user-chosen weekdays and a fixed message; goal-only conditional sending; a 4-hour follow-up; follow-up copy «ورد التسبيح في انتظارك — خصّص دقيقة وكمّل سبحتك».
- **Date:** 2026-12-19 | **Status:** Active
