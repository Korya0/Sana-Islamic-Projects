# Plan P4: Integration & QA close

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 6 lines 94–95, Part 7 lines 101–102 and 104–107
> **Approved by developer:** 2026-12-19

## Needs first
- [ ] Developer approves this phase plan (Gate 2).
- [x] No dependency, DI, router, native, or schema change expected; fixes stay wiring-only.
- [ ] Developer runs the integration journeys on a device and provides screenshots under `screenshots/tasbih/`.

## Owns
`integration_test/adhkar_tasbeeh_test.dart` (or a new tasbih integration file), wiring-only fixes surfaced by the final sweep, and `docs/modules/features/tasbih/README.md`, `status.md`, `docs/modules/README.md`, and `docs/decisions.md` if a final decision appears. No new production feature code.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Extend the integration journeys with seeded storage: open at a saved 9,999 count and count once (compact 10 thousand), reach an item target → dialog → X → keep counting, «جولة جديدة» clears the item while today's count stays, and reset cancel/confirm. Keep reminder journeys in widget/unit tests because the OS permission dialog is not drivable here | Part 7 line 104; Part 6 line 92 | `flutter analyze` + developer runs `flutter test integration_test` on a device | M |
| 2 | Final RTL/l10n/text-scale/dark/reduce-motion sweep over the changed views, dialogs, sheets, stats/nav row, preset chips, and reminder section; fix only wiring or token gaps and add the missing widget checks | Part 6 lines 94–95; Part 7 lines 101–102, 105 | `dart format .` + `flutter analyze` + full `flutter test` | M |
| 3 | Confirm no test was removed, skipped, or weakened for the old cap or the revised behavior; document the reminder coverage split (widget/unit vs device) | Part 7 lines 101–104 | full `flutter test` (exact count reported) | S |
| 4 | Close the feature docs: README summary, final `status.md`, `docs/modules/README.md` state, and `docs/decisions.md` if needed; request screenshots and final sign-off | Part 7 lines 106–107 | doc review + developer sign-off | S |

## Checkpoint
After task 4: `dart format .` + `flutter analyze` + full `flutter test`, then the developer:
1. Runs the integration journeys on a device.
2. Takes screenshots of every changed view/state into `screenshots/tasbih/`.
3. Confirms the feature docs and the final review sign-off.

## Handed to the integration phase
- This is the integration phase; nothing is handed further.
- The spec `[ ]` boxes, screenshots, and final acceptance stay developer-owned.
