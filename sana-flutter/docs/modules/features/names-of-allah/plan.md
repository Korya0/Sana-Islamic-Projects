# Master plan: Names of Allah (أسماء الله الحسنى)

> **Spec:** `spec.md`
> **Created:** 2026-12-19
> **Size:** split into phases
> **Split approved by developer:** approved (2026-12-19)

## Gate confirmations
- [x] Phase split (`P0`, `P1`, `P2`) approved by the developer (2026-12-19).
- [x] Bundled JSON content (`rn0x/Names_Of_Allah_Json`, MIT) verified by the developer (2026-12-19); retain production confirmation for the release gate.

## Phases
| ID | Phase | Spec lines covered | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|
| P0 | Foundation, Data & Shared Core | Part 3 (2) + JSON asset & feature data/DI/routes/l10n | none | none | `plan-p0.md` | done |
| P1 | Home Entry & 99 Names Grid | Part 1 (10) + Part 1 unit/widget tests | P0 | P2 (after P0) | `plan-p1.md` | done |
| P2 | Name Detail View & Integration | Part 2 (9) + Part 4 QA/integration tests | P0, P1 (nav wiring) | none | `plan-p2.md` | done |

## File ownership
| Phase | Owns (creates and edits) |
|---|---|
| P0 | `assets/json/names_of_allah/asma_allah_alhusna.json`, `lib/core/widgets/` (unified AppBar), existing feature views adopting unified AppBar, `lib/features/adhkar/presentation/widgets/reader/adhkar_reader_content.dart` (remove copy toast), `lib/features/names_of_allah/data/`, `lib/core/di/`, `lib/core/router/`, `lib/l10n/`, `pubspec.yaml` (assets entry only) |
| P1 | `lib/features/names_of_allah/presentation/cubit/`, `lib/features/names_of_allah/presentation/views/names_of_allah_view.dart`, `lib/features/names_of_allah/presentation/widgets/` (grid/home cards), `test/features/names_of_allah/` (cubit + grid widget tests) |
| P2 | `lib/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart`, detail widgets, `test/features/names_of_allah/` (detail widget tests), `integration_test/` |

## Shared files (edited only by P0)
`pubspec.yaml` (register asset folder), `lib/core/di/`, `lib/core/router/`, `lib/l10n/`, `lib/core/widgets/`.

## Integration phase
`P2` completes the detail screen navigation, runs the full `dart format .`, `flutter analyze`, `flutter test`, and integration smoke checks.

## Risks and unknowns
- **Existing AppBar variations:** Adhkar and Qibla views may have slightly different header layouts (actions, subtitles, sliver vs normal AppBar). P0 will inspect them before designing the unified `core/` AppBar so nothing regresses.
- **Asset registration in `pubspec.yaml`:** Adding `assets/json/names_of_allah/` touches `pubspec.yaml` (ask-first boundary in `AGENTS.md`, covered by P0 plan approval).
