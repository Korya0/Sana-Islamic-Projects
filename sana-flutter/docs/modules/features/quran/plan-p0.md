# Plan P0: Foundation & Vendored Package

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 4 maintenance-doc requirement + shared package, asset, permission, l10n, and route-constant foundation for Parts 1–4.
> **Approved by developer:** 2026-12-25

## Needs first
- [x] Dependency & vendoring approval (`packages/quran_library` 5.0.1, `get`, `flutter_svg`) — 2026-12-25.
- [x] Permission approval (`android.permission.INTERNET` + `quran_library` manifest permissions) — 2026-12-25.
- [ ] Developer approval of this P0 task list (Gate 2).

## Owns
- `packages/quran_library/**`
- `assets/svgs/quran_back_arrow.svg`
- `docs/modules/features/quran/local_library_maintenance.md`
- `pubspec.yaml`
- `android/app/src/main/AndroidManifest.xml`
- `lib/core/l10n/app_ar.arb` (+ generated `lib/core/l10n/generated/*`)
- `lib/core/router/app_routes.dart`
- `lib/core/constants/app_assets.dart`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Copy `packages/quran_library` (5.0.1) verbatim from `muslim_app` (excluding `.dart_tool/` and `android/.gradle/` caches) and copy `assets/svgs/quran_back_arrow.svg` | Part 4 ("The Quran library is kept as a vendored local package") + Part 2 (custom back-arrow asset) | Files exist; `LICENSE` & `NOTICE` preserved | S |
| 2 | Create `docs/modules/features/quran/local_library_maintenance.md` documenting upstream version (`5.0.1`), every local patch file/behavior, rules for future edits, and step-by-step upgrade procedure | Part 4 ("every intentional local patch, upstream version reference, and upgrade procedure is recorded") | Manual doc review | S |
| 3 | Update `pubspec.yaml` (`quran_library` path dep, `get: ^4.7.3`, `flutter_svg: ^2.0.17` or compatible with `quran_library`) and add `android.permission.INTERNET` to `android/app/src/main/AndroidManifest.xml`, then run `flutter pub get` | Parts 1–4 foundation | `flutter pub get` succeeds with zero solver errors | S |
| 4 | Add `AppRoutes.quran` / `AppRoutes.quranName`, `AppAssets.quranBackArrow`, and all Quran Arabic l10n keys to `lib/core/l10n/app_ar.arb` (no hardcoded strings), then run `flutter gen-l10n` | Parts 1–4 labels & route foundation | `flutter gen-l10n` succeeds; `dart format .`; `flutter analyze` zero warnings | S |

## Checkpoint
After P0: `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, and existing `flutter test` all pass cleanly; `packages/quran_library` is vendored and documented in `local_library_maintenance.md`.

## Handed to the integration phase
`P3` will register `Quran` DI, mount the route in `app_router.dart`, and compose `QuranReadingSection` at the top of `HomeView`.
