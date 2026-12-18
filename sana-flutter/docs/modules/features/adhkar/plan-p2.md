# Plan P2: Tasbeeh

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 2 lines 56-77; Part 5 lines 124-127, 133-134, 138-140 (shared settings, forms, feedback).
> **Approved by developer:** 2026-12-16 (Gate 2) with one design note: reading and tasbeeh overlap a lot, so shared pieces are reused instead of rebuilt (same counter ring, card layout, settings sheet).
>
> **Reuse strategy (developer note):** the tasbeeh screen and the reader share `AdhkarCounterRing`, `AdhkarSettingsSheet`, the reading font steps, and the `AppCard`-based reading layout. When the tasbeeh screen first needs a piece the reader already has (the counting pill, the card shell), extract it into a shared widget under `presentation/widgets/` at that point (second real use), keeping the P1 tests green - never a speculative extraction before the consumer exists.

Tasbeeh slices live under the same feature folders: `data/` tasbeeh store, `domain/` tasbeeh, `presentation/` tasbeeh cubits/views/widgets. Reuses the P1 pieces: reading-card layout, `AdhkarCounterRing`, `AdhkarSettingsSheet`, `AppBottomSheet`/`AppDialog`, `AppTextField`, `AppPressable`, `Result`.

## Needs first
- Nothing new: Hive via `LocalStorage` already exists and no package is required (if one appears mid-phase, stop and ask).

## Owns
`lib/features/adhkar/{data,domain,presentation}/**` tasbeeh slices, `test/features/adhkar/**` for the same. Shared-file edits (router, DI, ARB, storage keys) are listed under Handed to integration and applied at the P2 wiring task under this plan's approval.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Domain: `TasbeehItem` entity (id, text, target?, count) + `TasbeehRepository` contract + pure counter rules (tap increments; at target the next tap starts a new cycle at one; free counting capped at 9999; targets accept at most four digits; home gauge shows count wrapped at 1000 in free mode) | Part 2 lines 65-71 | `flutter test test/features/adhkar/domain` | S |
| 2 | Data: `TasbeehItemModel` + local data source over `LocalStorage` (one JSON list + selected id, corrupt payload falls back without destroying it) + `TasbeehRepositoryImpl` returning `Result`, in-memory fake | Part 2 lines 70-71; Part 5 line 140 | `flutter test test/features/adhkar/data` | M |
| 3 | `TasbeehCubit`: load, select item, increment/decrement/reset with the task-1 rules, persist count/target on every settled change, expose the selected item and the list; haptics through the existing injectable hook | Part 2 lines 65-68, 70-71 | `flutter test test/features/adhkar/presentation/cubits` | M |
| 4 | `TasbeehDotRing` (33-dot circular gauge with the count inside, used by the home card) | Part 2 lines 59, 71 | widget test in `test/features/adhkar/presentation/widgets` | S |
| 5 | Home tasbeeh card: empty initial card (title «السبحة», hint «اختر ذكر», three preset chips each with 33 beneath, «إنشاء سبحة» header action; the loading state never flashes this empty card) and saved card (zikr on two lines, ring gauge with count, one «متابعة التسبيح» action, no remaining-count line) | Part 2 lines 56-59 | `flutter test test/features/adhkar/presentation` | M |
| 6 | `TasbeehView`: reading-card layout, text + counter centered together, long text scrolls inside, counter + decrement/reset pill + hint, edit/delete icon-only inside the card, three-dot opens the shared settings sheet, «قائمة السبح» and «إنشاء سبحة» actions | Part 2 lines 60, 65-69 | `flutter test test/features/adhkar/presentation` | M |
| 7 | Saved-items sheet («قائمة السبح»: select/edit/delete a shown item) + create/edit form (text field «نص السبحة» max 500 chars with fixed-height scrolling box, whitespace collapsed, target, validation incl. duplicates, delete confirmation) | Part 2 lines 61, 75-77; Part 5 lines 131-134 | `flutter test test/features/adhkar/presentation` | M |
| 8 | Wiring: `/tasbeeh` route, tasbeeh card above the adhkar section on the home, DI registrations, `adhkar_*` ARB additions | Enables Part 2 in the running app | `flutter analyze` + `flutter test` | S |
| 9 | Integration test: preset add -> count -> target cycle -> reopen app shows the persisted count | Part 8 line 171 subset | `flutter test integration_test/adhkar_tasbeeh_test.dart -d <device>` | M |

## Checkpoint
- C4 (after task 8): `flutter run` -> home shows the tasbeeh card above the categories -> open the screen -> count, decrement, reset -> create/edit/delete an item -> settings sheet changes the font -> restart and counts are still there.
- C5 (after task 9 + full `flutter test`): P2 ready for the independent code review; the developer marks spec boxes.

## Handed to integration
- `storage_keys.dart`: tasbeeh items + selected id keys. `service_locator.dart`/`adhkar_di.dart`: tasbeeh data source/repository/cubit factories. `app_router.dart`: `/tasbeeh` route and the tasbeeh card in the home composition. `app_ar.arb`: tasbeeh keys (+ gen-l10n).

## Risks
- Persisting every tap could hammer storage -> write on settled changes (or a short debounce) and test that a quick sequence of taps still ends persisted.
- Home card and tasbeeh screen hold separate cubits over the same storage -> returning to the home must re-read the latest saved state (spec line 139).
- The 33-dot ring is painted per frame -> CustomPainter with a cheap shouldRepaint, verified at 200% text scale.
- Preset chips create items with target 33 -> duplicate presets and the 9999 cap need explicit tests.
