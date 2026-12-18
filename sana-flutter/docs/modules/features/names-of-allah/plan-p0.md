# Plan P0: Foundation, Data & Shared Core

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 3 (shared AppBar + remove Adhkar copy toast) + bundled JSON & data/DI/routes/l10n foundation
> **Approved by developer:** approved (2026-12-19)

## Needs first
- [ ] Approve `plan-p0.md` (includes adding `assets/json/names_of_allah/` to `pubspec.yaml` per `AGENTS.md`).

## Owns
`assets/json/names_of_allah/asma_allah_alhusna.json`, `pubspec.yaml` (assets block only), `lib/core/widgets/`, `lib/features/adhkar/presentation/` (header migration + remove copy toast), `lib/features/qibla/presentation/views/qibla_view.dart` (header migration), `lib/features/names_of_allah/data/`, `lib/core/di/`, `lib/core/router/`, `lib/l10n/`, and related unit tests.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Download `asma_allah_alhusna_saeed_alqahtani.json` from `rn0x/Names_Of_Allah_Json`, strip `book_reference` & `sources`, save to `assets/json/names_of_allah/asma_allah_alhusna.json`, and register in `pubspec.yaml`. | Part 2 (omit book metadata) + offline data | `flutter pub get` | S |
| 2 | Create unified `AppSliverAppBar` (and/or `AppTopBar`) in `lib/core/widgets/` and migrate `qibla_view.dart` + `adhkar` headers (`adhkar_screen_header.dart`, `editor_header.dart` callers) to use it. | Part 3 (Unified AppBar in `core/`) | `flutter analyze` + `flutter test` (adhkar & qibla) | M |
| 3 | Remove redundant `AppToastType.success` on copy in `adhkar_reader_content.dart` (keep error toast). | Part 3 (Remove Adhkar copy toast) | `flutter test test/features/adhkar/` | S |
| 4 | Create `NameOfAllahModel`, `NamesOfAllahLocalDataSource`, `NamesOfAllahRepository` (+ `Impl` + fake) in `lib/features/names_of_allah/data/`, plus unit tests. | Part 1 & 2 data + Part 4 unit tests | `flutter test test/features/names_of_allah/` | S |
| 5 | Register `NamesOfAllah` DI in `lib/core/di/`, route constants & `names_of_allah_router.dart` in `lib/core/router/`, and Arabic l10n keys in `lib/l10n/` (`flutter gen-l10n`). | Part 1 & 2 wiring | `dart format .` + `flutter analyze` + `flutter test` | S |

## Checkpoint
`flutter analyze` clean (zero warnings) and all existing Adhkar/Qibla tests + new `NamesOfAllahRepository` unit tests pass.

## Handed to the integration phase
None (shared files `pubspec.yaml`, `core/di`, `core/router`, `l10n` are owned and wired in P0).
