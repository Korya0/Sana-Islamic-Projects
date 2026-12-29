# Status: Quran

> **Updated:** 2026-12-29
> **Branch:** `feature/quran-ayah-share` (worktree: `C:\Sana-Islamic-Projects-quran-share`)

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| P0 Foundation & Vendored Package | done | `initialize-repo` | `pub get`, `gen-l10n`, `analyze` (0 issues), `test` (714/714 passed) |
| P1 Domain, Cubit & Microphone Service | done | `quran` | `analyze` (0 issues), P1 tests (17/17 passed) |
| P2 Reader View, Home Section & Reader Widgets | done | `quran` | `analyze` (0 issues), help guide removed per developer request |
| P3 Integration, Verification & Docs | done | `quran` | DI + router + `HomeView` + `AudioServiceActivity` + code review fixes |
| P4 Ayah Image Share (Single Image) | done (awaiting device check & commit approval) | `feature/quran-ayah-share` | `AyahMenuDialog` share action, `AyahShareCard`, `AyahShareMeasurer`, `AyahShareSheet`, `share_plus` `13.3.1`, `analyze` (0 issues), `test/features/quran` passed |

## Done
- `discovery.md` completed (Stage A/B resolved with developer).
- `docs/decisions.md` updated with `quran_library` vendoring and `INTERNET` permission decisions.
- `spec.md` approved by developer on 2026-12-25.
- `plan.md` created (awaiting split approval).
- P1 complete: `QuranInitFailure`, `MicrophonePermissionFailure`, `MicrophoneSettingsFailure`, `core/services/microphone/`, `InitializeQuranUseCase`, `QuranLibraryShortcut`, `QuranState`/`QuranCubit` + 17 unit tests. Verified: `flutter analyze` (No issues found), `flutter test test/core/services/microphone test/features/quran` (17/17 passed).
- P2 complete: `AppActionToolbar`, `AppActionToolbarDivider`, `AppIconLabelButton`, `AppIcons.microphone`/`tafsir`, `QuranHelpDialog` (3 illustrated pages), `QuranReadingSection`, `QuranView` (split into `widgets/reader/*`, constants centralized in `AppConstants`/`AppSpacing`, `get` confined to `quran_library_reader.dart`) + widget tests (Light & Dark). Verified: `flutter analyze` (No issues found), `flutter test test/features/quran` (17/17 passed).
- P3 complete: `quran_di.dart` registered in `service_locator.dart`, `quran_router.dart` wired into `app_router.dart` (`QuranReadingSection` first at top of `HomeView`), compact-screen overflow fixed in `AdhkarHomeSection` empty/failed states, `README.md`/`plan.md`/`status.md` updated. Verified: `flutter analyze` (No issues found), full suite (`738/738` passed after fixing `app_test.dart`).

## In progress
- None. All phases (P0–P3) complete and verified.

## Next
- Manual Android device test for ayah image share (long-press → share button next to copy → light/dark toggle → share to WhatsApp/gallery, verify Arabic font & SVG banner crispness).
- Save screenshots (light & dark) in `screenshots/quran/`.
- Developer approval for commits on `feature/quran-ayah-share` and merging with `adhkar` later.
- Update Play Store Data Safety form for `RECORD_AUDIO` and `INTERNET` before releasing.

## Open questions
- Play Store Data Safety note update before release (non-blocking).
- Local Web debug compatibility with `sherpa_onnx`/`record` (`unverified`, Android only shipped).

## Decisions made this session
- Project-wide decisions recorded in `docs/decisions.md` (2026-12-25).

## Resume
All phases (P0–P3), code-review fixes, and developer manual approval (`spec.md` checked off) are complete. Next: merge branch `quran` into main (or open a PR) and update Play Store Data Safety before release.
