# Plan P3: Integration, Verification & Docs

> **Master plan:** `plan.md`
> **Spec lines covered:** Full end-to-end integration (DI, routing, `HomeView` first section, final verification, and documentation hand-off).
> **Approved by developer:** 2026-12-25

## Needs first
- [x] P0, P1, and P2 complete and verified.
- [x] Developer approval of this P3 task list (Gate 2).

## Owns
- `lib/core/di/features/quran_di.dart`
- `lib/core/di/service_locator.dart`
- `lib/core/router/app_router.dart`
- `docs/modules/features/quran/README.md`
- `docs/modules/features/quran/status.md`
- `docs/modules/features/quran/plan.md`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add `lib/core/di/features/quran_di.dart` registering `MicrophonePlatform`, `MicrophonePermissionService`, `InitializeQuranUseCase`, and `QuranCubit`, and call `setupQuranDependencies(getIt)` from `service_locator.dart` | Core DI wiring | `flutter analyze` | S |
| 2 | Add `GoRoute` for `AppRoutes.quran` (`QuranView(initialShortcut: state.extra as QuranLibraryShortcut?)`) and mount `QuranReadingSection` as the first section at the top of `HomeView` in `app_router.dart` | Navigation & Home placement | `flutter analyze` | S |
| 3 | Run full verification (`dart format --set-exit-if-changed` on touched files, `flutter analyze`, full `flutter test`) | Verification gate | `flutter analyze` (0 issues); `flutter test` (all pass) | M |
| 4 | Update `docs/modules/features/quran/README.md`, `plan.md`, and `status.md` with final file list, test totals, and any follow-ups | Documentation hand-off | Manual review | S |

## Checkpoint
After P3: feature is fully wired into DI, router, and `HomeView`; `flutter analyze` has zero issues; full `flutter test` suite passes; docs reflect final state.
