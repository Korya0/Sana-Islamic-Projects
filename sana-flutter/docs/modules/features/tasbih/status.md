# Status: Tasbih enhancements

> **Updated:** 2026-12-19
> **Branch:** feature/azkar

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | feature/azkar | Spec approved by developer 2026-12-19 (Gate 1) |
| Coding — Slice (master plan) | done | feature/azkar | `plan.md` split approved by developer 2026-12-19 (Gate 2) |
| Coding — P0 plan | done | feature/azkar | `plan-p0.md` approved by developer 2026-12-19 |
| Coding — P0 implementation | done | feature/azkar | Developer verified in the app and approved 2026-12-19. Above-target display tweak + stale cap removal applied; `dart format .` 0 changed, `flutter analyze` clean, full `flutter test` 597 passed. Committed as `22b17b7` (`feat(adhkar): raise count cap with compact display and above-target counting`, 42 files) |
| Coding — P1 plan | done | feature/azkar | `plan-p1.md` approved by developer 2026-12-19 |
| Coding — P1 implementation | done | feature/azkar | Developer approved the commit 2026-12-19 after the fresh-context review fixes. `dart format .` 0 changed, `flutter analyze` clean, full `flutter test` 648 passed. Committed as `129abb3` (`feat(adhkar): rework tasbih goals, stats, and dialogs`, 32 files) |
| Coding — P2 implementation | done | feature/azkar | Reset confirmation in the shared counter bar (reader + tasbeeh), screen-specific messages, header X only, decrement immediate. Fresh-context review passed with suggestions fixed; full `flutter test` 652 passed. Committed as `fd49b34` (`feat(adhkar): confirm counter resets before clearing`, 13 files) |
| Coding — P3 implementation | done | feature/azkar | Developer verified in the app 2026-12-19. Fresh-context review findings fixed; full `flutter test` 690 passed. Committed as `51e755e` (`feat(adhkar): add daily tasbih reminder`, 42 files) |
| Coding — P4 Integration & QA | done | feature/azkar | `plan-p4.md` approved and executed: seeded integration journeys added, final RTL/l10n/text-scale/dark/reduce-motion sweep passed, test inventory confirmed, feature docs closed, and the 4 integration journeys passed on the connected device (`flutter test integration_test/adhkar_tasbeeh_test.dart -d R9AT2059S7L`). Screenshots deferred with Adhkar/Qibla/Names of Allah (developer). `dart format .` 0 changed, `flutter analyze` clean, full `flutter test` 690 passed. Committed as `3070f36` (`test(adhkar): close tasbih integration and QA`, 6 files) |

## Done
- 2026-12-29: the initial three-preset state uses separate bordered chips beside each other, with no card wrapper. «إنشاء سبحة» is below the chips as a text-only action with a leading `+` icon. The shared Tasbeeh preset widget and home-section regression tests cover the layout; focused Tasbeeh widget tests and scoped analysis pass.
- `discovery.md`, `spec.md`, feature `README.md` stub, and `status.md` created/updated.
- `docs/modules/README.md` lists Tasbih (`In development`); `docs/backlog.md`, `docs/decisions.md`, and `docs/modules/features/adhkar/spec.md` (visible amendments) updated.
- Final developer amendments (round 4): reminder auto-enables on opening the tasbih screen once notification permission is already granted (no extra setup; manual off stays off); follow-up shortened to 2 hours; follow-up copy «وردك مش هياخد ٣ دقايق — كمّل سبحتك».
- Spec approved 2026-12-19: 55 requirements across 7 Parts, all Open Questions closed, Status stays Draft until implementation starts.
- Developer approved the per-phase quality gate 2026-12-19: each phase = `dart format .` + `flutter analyze` + full `flutter test` → developer device verification → fresh-context independent `code-review` before the next phase.
- Master `plan.md` written 2026-12-19: 5 sequential phases (P0 numbers/compact/reading above-target, P1 goal/stats/new round, P2 reset confirmation/presets, P3 daily reminder notification, P4 integration & QA close).
- Phase split approved by developer 2026-12-19 (Gate 2).
- Reminder scheduling design confirmed with developer 2026-12-19: OS-level daily recurring reminder + daily recurring follow-up (T+2h), re-armed on app open after the first reminder; no background isolate or new package.
- `plan-p0.md` approved by developer 2026-12-19 (5 tasks, 2 checkpoints, no shared-wiring hand-off).
- P0 tasks 1–5 implemented:
  - New shared `AppNumberFormatter` (`lib/core/utils/formatters/app_number_formatter.dart`) and `AppNumberText` (`lib/core/widgets/app_number_text.dart`) with Arabic-Indic digits, compact «ألف»/«مليون»/«مليار» units (one decimal, half-up, boundary promotes to next unit, no trailing «٫٠»), full-value semantics, scale-down without overflow. ARB units `appNumberThousand`/`appNumberMillion`/`appNumberBillion` generated via `flutter gen-l10n`.
  - `AdhkarLimits.countCap = 999999999`; 9-digit validators and forms; `targetInvalid` message «من 1 لـ 999,999,999» derived from the shared cap; `TasbeehItemModel`/`CustomAzkarModel` load values above 9999 as stored and clamp only above 999,999,999; old saved values unchanged; corrupted fallbacks unchanged.
  - `AdhkarCounterRing`, `AdhkarCounterTap`, `AdhkarCounterBar`, `TasbeehDotRing` and `TasbeehView` use nullable `target` for free counting: free mode shows the real compact count while ring/dot progress wraps at 1000; targeted mode shows remaining; completed target shows the check; tap semantics expose full remaining/target or full free count (compact text excluded from semantics).
  - Reading above-target: `ReaderCubit._incrementAt` still auto-advances on first reaching a target, and taps/volume-up on an already-completed item keep counting up to the shared cap without auto-advance or extra completion signals; counter bar default rule follows the cap, not the target; `applyUpdatedItems` keeps above-target counts by id (clamped only to the shared cap).
  - Old-cap tests updated across the 7 files and new widget/unit tests added (cap validation, free/targeted/completed/at-cap compact states, semantics, 200% text scale, cap boundary, above-target taps/volume, bar increment gating).
  - Developer verified P0 in the app and approved 2026-12-19; requested above-target visibility and cleanup:
    - Above a completed target, the check stays visible but faded (`AppConstants.opacity40`) with the actual count overlaid (compact above 1,000; full value for screen readers), continuing to the shared cap. Covered by ring, tap, and reader view tests.
    - Removed the unused stale `AppSpacing.adhkarCountCap = 9999` from `lib/core/theme/app_spacing.dart`.
  - Final P0 check before commit: `dart format .` 318 files 0 changed, `flutter analyze` no issues, full `flutter test` 597 passed.
  - Recorded the above-target display decision in `spec.md` (Part 1 line 23 amendment) and `docs/decisions.md`.
  - P0 committed 2026-12-19 from repo root as `22b17b7` (`feat(adhkar): raise count cap with compact display and above-target counting`), covering all 42 changed files including the approved `app_spacing.dart` cleanup and docs.
- `plan-p1.md` drafted 2026-12-19 for developer approval: 9 tasks covering Part 2 lines 37–51 and Part 6 lines 92–93.
- `plan-p1.md` approved by developer 2026-12-19; P1 implemented and then revised from app feedback:
  - `TasbeehProgress` now holds only the global today/best-day/streak stats and the local-day keys; the global daily goal and round fields were removed.
  - Each tasbeeh item's own `targetCount` is its goal. Reaching it shows a per-item congratulation with X and «جولة جديدة»; the primary action resets only that item. Free items never show it.
  - Item counters reset on local-day rollover (load, resume, and before a count); the global stats roll over separately. No timer, and a rollover alone never writes to disk.
  - The goal card and goal sheet were removed; a compact stats row (today/best/streak) sits above the card; list/create moved into the options sheet next to settings.
  - The stats card sits above the text card, with the labels beside their numbers and dividers between the three stats. Below it, a plain row shows «السابق» | «السبحة x من y» | «التالي».
  - The home saved card no longer shows the today indicator: just the zikr, gauge, and continue action.
  - Adhkar reader: completing every item no longer exits the screen. It shows a congratulation dialog with an optional «خروج» action; the header X or a tap outside dismisses it and the user stays and keeps counting freely.
  - Revised P1 check: `dart format .` 324 files 0 changed, `flutter analyze` no issues, full `flutter test` 648 passed.
  - Fresh-context independent review 2026-12-19 (verdict: approve with suggestions). Fixed every Should-fix finding: count-path rollover tests without `refreshDay`, idempotent `refreshDay` (no re-emit when counts are already zero), 200% tests on a 360×640 surface, and tap-target/label guidelines for the new nav and menu. Also fixed stale comments, trimmed day-key validation, guarded menu actions while loading, and replaced inline skeleton values with named constants. Optional items left: extracting the duplicated private menu tile and queueing a second goal signal while the dialog is open.
  - P1 committed 2026-12-19 as `129abb3` (`feat(adhkar): rework tasbih goals, stats, and dialogs`, 32 files) after the developer approved the commit.
- P2 reset confirmation implemented 2026-12-19 after developer approval of `plan-p2.md`: the shared `AdhkarCounterBar` reset button opens an `AppDialog`; the header X or an outside tap keeps the counter, confirm clears only the active counter, and decrement remains immediate. Each screen passes its own message: the reader has no stats, the tasbeeh mentions that daily stats stay. There is no outline cancel button; the header X is the only close. Covered in the counter-bar test plus reader and tasbeeh view tests. The dialog closes via `context.pop` from `app_navigation_extensions.dart` (developer requirement; the counter-bar harness uses GoRouter). Fresh-context review 2026-12-19: approve with suggestions; fixed the a11y guideline coverage, the X-dismissal assertion, the X tooltip, the stats assertion, the 200% dialog test, and the l10n key naming. P2 check: `dart format .` 324 files 0 changed, `flutter analyze` no issues, full `flutter test` 652 passed.
- Early P2 preset slice done 2026-12-19 at developer request: the three chips are name-only with the salawat first («اللهم صلِّ على محمد»، «أستغفر الله»، «الحمد لله»), preset items are created with no target (free counting), the unused `AdhkarLimits.tasbeehPresetTarget` is removed, and the stale integration journey was simplified to free counting. The reset-confirmation half was implemented later in P2 (see the P2 entry above). This slice was later folded into the revised P1 layout; the current check is in the P1 entry above.
- P2 committed 2026-12-19 as `fd49b34` (`feat(adhkar): confirm counter resets before clearing`, 13 files).
- `plan-p3.md` drafted 2026-12-19 for the daily tasbih reminder: one reminder settings record (off by default, 12:00, manual-off), a scheduling spike first, shared permission guidance, daily main notification + same-day 2h follow-up cancelled on resume, tasbih payload routing, and the settings-sheet section.
- P3 daily tasbih reminder implemented 2026-12-19:
  - `TasbeehReminderSettings` (off by default, 12:00, `manualOff`) with a tolerant model, repository, and `tasbeehReminder` storage key.
  - `NotificationService` gained `scheduleDaily` (`matchDateTimeComponents.time`), `scheduleOnce` for the same-day 2h follow-up, and `cancelExact`; the fake covers both.
  - The permission/exact-alarm/battery guidance was extracted into `NotificationPermissionContent` and is shared by the adhkar reminder sheet and the tasbih reminder section.
  - `TasbeehReminderCubit` auto-enables on opening the screen when permission is granted and the user did not turn it off manually, persists the switch/time, schedules the daily reminder + follow-up, and re-arms/cancels the follow-up on resume.
  - The «تذكير يومي» switch and time row live in the tasbeeh options sheet's settings; the payload `tasbeeh/reminder` routes taps to the tasbih screen.
  - P3 check: `dart format .` 339 files 0 changed, `flutter analyze` no issues, full `flutter test` 690 passed.
- Tasbeeh header layout refined 2026-12-19: the divider between the navigation and stats cards was removed, the navigation card now takes more width (`flex: 3` vs `flex: 2`), and the preset chips size to their own text and wrap instead of being squeezed equally.
- Names of Allah detail back fixed 2026-12-19: the visited-name history was removed, so Back leaves the detail screen entirely while previous/next still move between names and sync the URL. The router test now asserts the exit to Home.
- Tasbih reminder entry refined 2026-12-19: the options sheet shows a «التذكير» item; it opens the permission guidance first when needed, then the reminder sheet with a header Save that enables only on a changed switch/time draft. The switch is merged with its label for screen readers.
- Tasbih back fixed 2026-12-19: `TasbeehView` now uses `context.popOrHome()`, so a screen opened from a notification (with no route beneath) can still leave to Home; covered by a view test.
- P3 independent review 2026-12-19 (verdict: request changes). Fixed: the follow-up no longer crosses midnight (with schedule tests); the stale integration assertion was removed; time-only Save keeps `manualOff` false; the storage key moved to `StorageKeys`; the draft default uses the entity constant; scheduling is serialized and rollback emits from the latest state; the follow-up is cancelled on app resume even outside the tasbih screen; the switch hides when permission is missing; menu a11y checks were restored; payload routing and manual-off semantics got tests; stale status lines were corrected.
- P4 Integration & QA 2026-12-19: the device integration journey was extended with seeded storage for counting past 9,999, the per-item dialog/new round preserving today's count, and reset cancel/confirm. The final RTL/l10n/text-scale/dark/reduce-motion sweep found no new wiring gaps, the test inventory was confirmed (nothing skipped or weakened for the old cap), and the feature docs were closed. Full `flutter test` 690 passed; the integration journeys still need a device, and screenshots plus final acceptance are developer-owned.

## In progress
- None. The Tasbih feature is implemented and committed through P4; screenshots are deferred with the other features.

## Next
- Developer-owned: spec acceptance boxes, screenshots (deferred), and any merge/PR action.
- Otherwise the feature is closed; the next step is whatever feature or backlog item the developer picks.

## Open questions
- Spec amendment pending developer sign-off: the approved `spec.md` still describes one global daily goal and auto-close on completion, while the implemented behavior follows the 2026-12-19 app feedback (per-item goal, global stats, completion dialog). The developer owns the spec `[ ]` updates.

## Decisions made this session
- Feature decisions: `spec.md` D-001..D-006.
- Project-wide decisions: `docs/decisions.md` entries dated 2026-12-19.
- P0 implementation rulings:
  - `AppNumberFormatter`/`AppNumberText` use Arabic-Indic digits for all values; compact units include «مليار» because 999,999,999 rounds to the next unit boundary («١ مليار»).
  - `AdhkarCounterRing`/`Tap`/`Bar` treat null `target` as free counting; `TasbeehView` passes `selected.targetCount` (nullable) instead of the old fallback to `tasbeehGaugeWrap`.
  - `ReaderCubit` gained an optional `initialState` constructor parameter (default `ReaderInitial`, no behavior change) so the 1 billion cap boundary can be tested deterministically without a giant loop.
  - Above-target reading display: faded completion check with actual count overlay (compact above 1,000; full screen-reader value); unused legacy `AppSpacing.adhkarCountCap` deleted with developer approval.
  - P0 plan spec coverage corrected to actual current spec lines: Part 1 lines 18–30 (11 requirements) + Part 7 line 103.
- P1 revised rulings (developer feedback 2026-12-19, implemented):
  - No global daily goal: each tasbeeh item's `targetCount` is its goal, and reaching it opens a per-item congratulation with X and «جولة جديدة» (only that item resets). Free items have no goal dialog.
  - Item counters reset on local-day rollover; global stats (today / best day / streak) stay across items. Streak changes on the first counted tap of a day per spec line 49; `lastPositiveDate` remembers a day with any positive count.
  - Optional clock injection on `TasbeehCubit` (defaults to `DateTime.now`); rollover on load/refreshDay/increment/decrement and on view/home resume; no timer and no disk write from rollover alone.
  - The goal card/sheet were removed; a compact stats row sits above the card and the list/create actions moved into the options sheet.
  - Adhkar reader completion is a dismissible congratulation dialog with an optional exit, never an automatic exit.

## Resume
- Read `docs/modules/features/tasbih/plan.md`, `status.md`, then the `code-review` skill for the revised P1 review.
- Commands run for the P3 check (2026-12-19): `flutter gen-l10n`, `dart format .` (339 files, 0 changed), `flutter analyze` (No issues found), full `flutter test` (690 passed).
- Commits on `feature/azkar`: P0 `22b17b7`, P1 `129abb3`, P2 `fd49b34`, names-of-Allah back fix `ffe211d`, P3 `51e755e`. P4 is not coded yet; read `plan-p4.md` first.
- Key revised files: `lib/features/adhkar/domain/entities/tasbeeh_progress.dart`, `saved_tasbeeh.dart`, `lib/features/adhkar/data/models/saved_tasbeeh_model.dart`, `data/constants/tasbeeh_keys.dart`, `presentation/cubits/tasbeeh/tasbeeh_cubit.dart` + `tasbeeh_state.dart`, `presentation/widgets/tasbeeh/tasbeeh_stats_row.dart`, `tasbeeh_saved_card.dart`, `tasbeeh_home_section.dart`, `presentation/views/tasbeeh_view.dart`, `presentation/views/adhkar_reader_view.dart`, `lib/core/l10n/app_ar.arb` + generated l10n, and matching tests. The old `tasbeeh_goal_card.dart`/`tasbeeh_goal_sheet.dart` were deleted.
- Reminder notification reuses `flutter_local_notifications` + shared `NotificationService` (weekly adhkar reminders plus the new daily/one-shot tasbih methods) and adhkar reminder permission guidance; no new package.
