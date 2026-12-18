# Plan P2: Name Detail View & Integration

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 2 (9 requirements: Detail view, Quran/Hadith/Scholarly sections, clickable related names, omit book metadata, Prev/Next 1–99) + Part 4 QA/integration tests
> **Approved by developer:** approved (2026-12-19)

## Needs first
- [ ] Approve `plan-p2.md`.

## Owns
`lib/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart`, `lib/features/names_of_allah/presentation/widgets/name_detail_*.dart`, `lib/core/router/features/names_of_allah_router.dart` (detail route), `test/features/names_of_allah/presentation/views/names_of_allah_detail_view_test.dart`, and `integration_test/` smoke flow if applicable.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Create `NamesOfAllahDetailView` with `AppSliverAppBar`, name number + diacritized name + short meaning + explanation, Quranic evidence (`AmiriQuran`), Hadith evidence, scholarly statements (hiding empty sections), clickable `related_names` chips, and no `book_reference`. | Part 2 (Detail content + related names + omit book metadata) | `flutter analyze` | M |
| 2 | Add bottom Previous / Next controls (disabled at 1 and 99) and wire `namesOfAllahDetail` route in `names_of_allah_router.dart`. | Part 2 (Sequential navigation 1–99) | `flutter test test/features/names_of_allah/` | S |
| 3 | Add widget tests for `NamesOfAllahDetailView` (all sections, hidden empty sections, Prev/Next boundary states, related name tap, 2.0 text scale, no-needless-scroll) + run full `dart format .`, `flutter analyze`, and `flutter test`. | Part 4 QA | `flutter test` | M |

## Checkpoint
Full flow works end-to-end (Home -> Grid -> Search -> Detail -> Related name -> Prev/Next 1–99), `dart format .`, `flutter analyze` (0 warnings), and all unit + widget tests pass.
