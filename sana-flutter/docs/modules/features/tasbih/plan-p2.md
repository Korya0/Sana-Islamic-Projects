# Plan P2: Reset confirmation

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 3 lines 57–61. Part 4 lines 67–69 was already implemented in P1 (`129abb3`).
> **Approved by developer:** 2026-12-19 (verbal approval; the Gate 2 checkbox below stays developer-owned)

## Needs first
- [ ] Developer approves this phase plan (Gate 2).
- [x] No dependency, DI, router, native, or schema change: one shared dialog in the existing counter bar.

## Owns
`lib/features/adhkar/presentation/widgets/common/adhkar_counter_bar.dart`, `lib/core/l10n/app_ar.arb` + generated l10n, and the matching counter-bar/reader/tasbeeh view tests. No cubit change is expected: `ReaderCubit.resetCurrent` and `TasbeehCubit.reset` already clear only the active counter.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add Arabic keys for the reset confirmation title, message, confirm action, and cancel/close tooltip; regenerate l10n | Part 3 line 61 | `flutter gen-l10n` + `flutter analyze` | S |
| 2 | In `AdhkarCounterBar`, route the reset button through a shared `AppDialog` confirmation (confirm = clear, cancel/X/outside = unchanged). Keep decrement immediate and untouched, and keep the reset disabled at zero | Part 3 lines 57–61 | `flutter test test/features/adhkar/presentation/widgets/common/adhkar_counter_bar_test.dart` | S |
| 3 | Cover both screens: the reader and tasbeeh reset buttons open the dialog, cancel keeps the count, confirm clears it while today's count/stats stay unchanged | Part 3 lines 57–60 | `flutter test test/features/adhkar/presentation/views/adhkar_reader_view_test.dart test/features/adhkar/presentation/views/tasbeeh_view_test.dart` | S |

## Checkpoint
After task 3: `dart format .` + `flutter analyze` + full `flutter test`, then the developer verifies in the app:
1. Reader: count a zikr, press reset → dialog; cancel keeps the count; confirm clears it.
2. Tasbeeh: count, press reset → dialog; cancel keeps it; confirm clears the item but today/best/streak stay.
3. Decrement still works immediately with no dialog.
4. The dialog reads clearly in RTL, light/dark, and at 200% text scale.

## Handed to the integration phase
- No DI/router/native wiring.
- One new ARB block generated with `flutter gen-l10n`; P4 only audits it.
- P4 owns the cross-phase integration journeys that exercise reset with the other tasbeeh/reading flows.
