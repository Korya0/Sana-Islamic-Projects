# Plan P0: Shared numeric foundation, compact display & reading above-target counting

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 lines 18–30 (11 requirements) + Part 7 line 103
> **Approved by developer:** 2026-12-19

## Needs first
- [x] Developer approves this phase plan (Gate 2) — approved 2026-12-19.
- [x] Cap 999,999,999 and compact display agreed (spec D-003); no new package; no DI/router changes in this phase.

## Owns
New shared number widget/formatter in `lib/core/widgets/` (+ `test/core/`); `lib/features/adhkar/domain/constants/adhkar_limits.dart`; cap-related validators/entities/models (`tasbeeh_validators.dart`, `tasbeeh_item.dart`, `tasbeeh_item_model.dart`, `custom_azkar_model.dart`); number-display widgets (`adhkar_counter_ring.dart`, `adhkar_counter_tap.dart`, `adhkar_counter_bar.dart` increment rule, `tasbeeh_dot_ring.dart`, `tasbeeh_saved_card.dart`, `tasbeeh_home_section.dart`, `tasbeeh_view.dart` display-only, `tasbeeh_form_sheet.dart`, `zikr_form_view.dart`); reading above-target (`reader_cubit.dart`, `adhkar_reader_view.dart`); ARB key block `appNumber*` + `targetInvalid` + generated l10n; matching tests + the 7 old-cap test files.

## Tasks
| # | Task | Covers (requirement) | Check | Size | Done |
|---|---|---|---|---|---|
| 1 | Raise `AdhkarLimits.countCap` to 999,999,999; add shared compact-number widget + formatter (Arabic-Indic digits, «ألف»/«مليون», max one decimal half-up with unit-boundary round-up, full value in a11y label, no overflow) with l10n unit strings | Part 1 lines 18, 26–30 | `flutter test test/core/widgets/...` | M | [x] |
| 2 | 9-digit input max + error message states `1..999,999,999` from the shared cap; `TasbeehItem` asserts/counting to the new cap; `TasbeehItemModel` & `CustomAzkarModel` load values above 9999 as stored and clamp only above 999,999,999; old saved data unchanged; corrupted fallbacks unchanged | Part 1 lines 18–22 | `flutter test test/features/adhkar/domain/... test/features/adhkar/data/models/...` | M | [x] |
| 3 | Use the shared number widget in every circular counter and gauge (reading remaining ring + tap a11y, tasbeeh ring, home gauge; free mode shows the real compact count while ring/dot wrap at 1000 may stay) | Part 1 lines 26–30 | widget tests for rings, counter bar, home section | M | [x] |
| 4 | Reading screen: auto-advance to the next incomplete zikr stays on completing a target; returning to a completed zikr and tapping (or volume-up) keeps incrementing above the target up to the cap without auto-advance; counter bar not blocked | Part 1 line 23 | `flutter test ...reader_cubit_test.dart ...adhkar_reader_view_test.dart` | M | [x] |
| 5 | Update the 7 existing test files asserting the old 9999 cap to 999,999,999 (no removals/skips/weakening); add widget tests for the range error message and compact states (free, targeted, completed, at cap) | Part 7 line 103; Part 1 lines 20, 26–30 | `dart format .` + `flutter analyze` + full `flutter test` | M | [x] |

## Checkpoint
- **Status 2026-12-19:** tasks 1–5 implemented; `dart format .` clean (0 changed), `flutter analyze` no issues, full `flutter test` 597 passed. Developer verified P0 in the app and approved commit; above-target faded-check/count overlay and removal of stale `AppSpacing.adhkarCountCap` applied and re-verified.
- After task 3: developer can run the app, enter a 9-digit target, count past 1,000/9,999 and see compact numbers with the full value in accessibility labels; a completed item counted above target keeps a faded check with the actual count overlaid.
- Phase verification after task 5: numbered steps for cap validation, old-data loading, compact display and above-target reading; developer reports → fresh-context `code-review` → next phase.

## Handed to the integration phase
None — no DI, router, or shared-service changes. ARB additions (`appNumber*`, updated `targetInvalid`) are done in P0 with l10n regenerated via the Flutter tool; P4 only audits.
