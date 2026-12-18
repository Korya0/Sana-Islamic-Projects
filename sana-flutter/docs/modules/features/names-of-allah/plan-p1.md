# Plan P1: Home Entry & 99 Names Grid

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 (all 10 requirements: Home entry, Grid, Search, Loading/Empty/Error states) + Part 4 unit/widget tests
> **Approved by developer:** approved (2026-12-19)

## Needs first
- [ ] Approve `plan-p1.md`.

## Owns
`lib/features/names_of_allah/presentation/cubit/`, `lib/features/names_of_allah/presentation/views/names_of_allah_view.dart`, `lib/features/names_of_allah/presentation/widgets/` (home card + grid card + skeleton), `lib/core/di/features/names_of_allah_di.dart` (register Cubit), `lib/core/router/` (wire home card next to Qibla + `namesOfAllah` route), and `test/features/names_of_allah/presentation/`.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Create `NamesOfAllahCubit` & `NamesOfAllahState` (initial/loading/loaded/error + Arabic-only search filtering by `name` & `meaning`) + register in `names_of_allah_di.dart` + unit tests. | Part 1 (loading, error+retry, instant Arabic search) + Part 4 unit tests | `flutter test test/features/names_of_allah/presentation/cubit/` | S |
| 2 | Create `NamesOfAllahHomeSection` (matching `QiblaHomeSection` card style) and wire it alongside `buildQiblaHomeSection` in `app_router.dart`. | Part 1 (Home entry card next to Qibla + navigation) | `flutter analyze` | S |
| 3 | Create `NamesOfAllahView` + `NameOfAllahGridCard` (matching Home Adhkar card style with internal scroll for long text) + `AppSliverAppBar` + Arabic-only search field via `AppValidators` + skeleton/error/empty-search states, and wire route in `names_of_allah_router.dart`. | Part 1 (Grid, unified AppBar, Arabic-only search, states) | `flutter test test/features/names_of_allah/presentation/views/names_of_allah_view_test.dart` | M |

## Checkpoint
User can tap the Names of Allah card on Home (next to Qibla), browse all 99 names in the Grid, and filter using Arabic-only search; `dart format .`, `flutter analyze`, and all `names_of_allah` tests pass.
