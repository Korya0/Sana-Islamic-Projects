# Status: Tasbih enhancements

> **Updated:** 2026-12-19
> **Branch:** feature/azkar

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | feature/azkar | Spec approved by developer 2026-12-19 (Gate 1) |
| Coding — Slice (master plan) | done | feature/azkar | `plan.md` split approved by developer 2026-12-19 (Gate 2) |
| Coding — P0 plan | done | feature/azkar | `plan-p0.md` approved by developer 2026-12-19 |
| Coding — P0 implementation | done | feature/azkar | Developer verified in the app and approved 2026-12-19. Above-target display tweak + stale cap removal applied; `dart format .` 0 changed, `flutter analyze` clean, full `flutter test` 597 passed. P0 committed before P1 planning |
| Coding — P1–P3 + P4 Integration & QA | not planned | — | Sequential; each phase ends with developer verification + fresh-context code review. Next: write `plan-p1.md` for developer approval |

## Done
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

## In progress
- None — P0 complete and ready for commit; next is planning P1 (daily goal, stats, new round) via `plan-p1.md` for developer approval before code.

## Next
- Write `plan-p1.md` (Part 2 lines 37–51 + Part 6 lines 92–93) for developer approval, resolving the round-state vs `TasbeehItem.counted()` interaction and injecting a clock/date provider for deterministic day-rollover tests.
- Reminder design details for P3 remain in `plan.md` (daily OS schedule `matchDateTimeComponents.time`, T+2h follow-up, cancel/re-arm on resume, notification taps route to tasbih screen, boot reschedule reuses existing receiver).

## Open questions
- None for P0. P1 plan must resolve the saved-data/round-state design (goal, today's count, best day, streak) and how `TasbeehItem.counted()` interacts with round progress; stop and ask if the spec contradicts itself.

## Decisions made this session
- Feature decisions: `spec.md` D-001..D-006.
- Project-wide decisions: `docs/decisions.md` entries dated 2026-12-19.
- P0 implementation rulings:
  - `AppNumberFormatter`/`AppNumberText` use Arabic-Indic digits for all values; compact units include «مليار» because 999,999,999 rounds to the next unit boundary («١ مليار»).
  - `AdhkarCounterRing`/`Tap`/`Bar` treat null `target` as free counting; `TasbeehView` passes `selected.targetCount` (nullable) instead of the old fallback to `tasbeehGaugeWrap`.
  - `ReaderCubit` gained an optional `initialState` constructor parameter (default `ReaderInitial`, no behavior change) so the 1 billion cap boundary can be tested deterministically without a giant loop.
  - Above-target reading display: faded completion check with actual count overlay (compact above 1,000; full screen-reader value); unused legacy `AppSpacing.adhkarCountCap` deleted with developer approval.
  - P0 plan spec coverage corrected to actual current spec lines: Part 1 lines 18–30 (11 requirements) + Part 7 line 103.

## Resume
- Read `docs/modules/features/tasbih/plan.md`, `plan-p0.md`, then `.agents/skills/coding/SKILL.md`.
- Commands run for P0 final check (2026-12-19): `flutter gen-l10n`, `dart format .` (318 files, 0 changed), `flutter analyze` (No issues found), full `flutter test` (597 passed).
- Key P0 files: `lib/core/utils/formatters/app_number_formatter.dart`, `lib/core/widgets/app_number_text.dart`, `lib/features/adhkar/domain/constants/adhkar_limits.dart`, `lib/features/adhkar/presentation/cubits/reader/reader_cubit.dart`, `lib/features/adhkar/presentation/widgets/common/adhkar_counter_{bar,tap}.dart`, `reader/adhkar_counter_ring.dart`, `tasbeeh/tasbeeh_dot_ring.dart`, `views/tasbeeh_view.dart`, forms/validators/models, `lib/core/l10n/app_ar.arb` + generated l10n.
- No commits made; reminder notification reuses `flutter_local_notifications` + shared `NotificationService` (currently weekly-only) and adhkar reminder permission sheet; no new package.
