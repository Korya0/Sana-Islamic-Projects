# Plan P1: Domain, Cubit & Microphone Service

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 2 (initialization, error/retry, shortcut tab resolution) + Part 4 (microphone permission check, request, and open-settings logic).
> **Approved by developer:** 2026-12-25

## Needs first
- [x] P0 complete (`quran_library` vendored, `pub get`, `gen-l10n`, `analyze`, `test` all green).
- [ ] Developer approval of this P1 task list (Gate 2).

## Owns
- `lib/core/error/failure.dart` (add `QuranInitFailure`, `MicrophonePermissionFailure`, `MicrophoneSettingsFailure`)
- `lib/core/services/microphone/**`
- `lib/features/quran/domain/**`
- `lib/features/quran/presentation/quran_library_shortcut.dart`
- `lib/features/quran/presentation/cubits/**`
- `test/core/services/microphone/**`
- `test/features/quran/domain/**`
- `test/features/quran/presentation/cubits/**`
- `test/features/quran/presentation/quran_library_shortcut_test.dart`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add `QuranInitFailure`, `MicrophonePermissionFailure`, and `MicrophoneSettingsFailure` to `lib/core/error/failure.dart` (localized via `AppLocalizations`, matching `LocationPermissionFailure`) | Parts 2 & 4 localized error mapping | `dart format`; `flutter analyze` | S |
| 2 | Port `core/services/microphone/` (`MicrophonePermissionService`, `MicrophonePermissionServiceImpl`, `MicrophonePlatform`, `PermissionHandlerMicrophonePlatform`) adapted to `sana-flutter`'s `Result`/`Failure`/`AppLogger` + unit tests | Part 4 ("checks microphone permission first... requests system permission... open app settings") | `flutter test test/core/services/microphone` | S |
| 3 | Port `InitializeQuranUseCase` (single-flight guard, `QuranInitFailure`) + `QuranLibraryShortcut` (`tabIndexFor` for 3-tab and 2-tab bars) + unit tests | Part 2 (init, retry, shortcut tab resolution) | `flutter test test/features/quran/domain test/features/quran/presentation/quran_library_shortcut_test.dart` | S |
| 4 | Port `QuranState` (sealed) & `QuranCubit` (`isClosed` guards, carries `Failure` so view renders localized `l10n` message) + unit tests | Part 2 (no skeleton loading state, error + retry) | `flutter test test/features/quran/presentation/cubits` | S |

## Checkpoint
After P1: all domain, cubit, shortcut, and microphone service unit tests pass; `dart format` and `flutter analyze` are clean (zero warnings).

## Handed to the integration phase
`P3` registers `MicrophonePlatform`, `MicrophonePermissionService`, `InitializeQuranUseCase`, and `QuranCubit` in `GetIt`.
