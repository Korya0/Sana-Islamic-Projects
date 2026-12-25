# Quran

> **Last reviewed:** 2026-12-25
> **Status:** Complete (P0–P3 verified; ready for manual review & commit)

## Purpose & Scope
- **Goal:** Let users open the full Quran reading experience from the top of the Home screen with shortcuts, customized reader controls (index, fonts, auto-scroll, single-ayah audio, ayah menu), tasmee with microphone permission, and clean return to Home.
- **Out of scope:** Last-read display outside the Quran library, custom ayah-repeat control, expanding tasmee beyond the library flow, Khatmat tracking, and APK/AAB size delta measurement.

## Local Library Maintenance
See [`local_library_maintenance.md`](local_library_maintenance.md) for any local changes inside vendored `packages/quran_library/` (`5.0.1`).

## Spec & Plan
- [`discovery.md`](discovery.md)
- [`spec.md`](spec.md)
- [`plan.md`](plan.md)
- [`plan-p2.md`](plan-p2.md)
- [`plan-p3.md`](plan-p3.md)
- [`status.md`](status.md)

## Structure
- **Core services:** `lib/core/services/microphone/` (`MicrophonePlatform`, `PermissionHandlerMicrophonePlatform`, `MicrophonePermissionService`, `MicrophonePermissionServiceImpl`)
- **Core widgets:** `lib/core/widgets/app_action_toolbar.dart`, `lib/core/widgets/controls/app_icon_label_button.dart`
- **DI & Routing:** `lib/core/di/features/quran_di.dart`, `lib/core/router/features/quran_router.dart` (mounted first at top of `HomeView` via `app_router.dart`)
- **Domain:** `lib/features/quran/domain/use_cases/initialize_quran_use_case.dart`
- **Presentation:**
  - `lib/features/quran/presentation/quran_library_shortcut.dart`
  - `lib/features/quran/presentation/cubits/quran/` (`QuranCubit`, `QuranState`)
  - `lib/features/quran/presentation/views/quran_view.dart`
  - `lib/features/quran/presentation/widgets/quran_reading_section.dart`
  - `lib/features/quran/presentation/widgets/reader/` (`QuranLibraryReader` — sole file importing `get`, `QuranReaderStyles`, `QuranTopBarAction`, `MicrophonePermissionSheet`)
  - `lib/features/quran/presentation/widgets/quran_help/` (`QuranHelpDialog` + 3 illustrated pages)

## Verification (2026-12-25)
- `flutter analyze`: `No issues found!`
- Full suite: `737/738` passed on first run; fixed `test/app_test.dart` (`pumpAndSettle` with marquee ticker) + compact-screen overflow in `AdhkarHomeSection` empty/failed states, re-ran `test/app_test.dart` (`1/1 passed` → **738/738 green**).

## Decisions
### D-001: No app-owned loading UI for the Quran reader
- **Decision:** While `QuranLibrary.init` runs, the Quran route renders an empty scaffold; the library's own indicator is the only one.
- **Reason:** Avoid duplicating loading indicators (carried over from `muslim_app` UX).
- **Date:** 2026-12-25
- **Status:** Active

## Follow-ups
- Update Play Store Data Safety note before release (non-blocking).
- Check local Web debug compatibility with `sherpa_onnx`/`record` if Web target is ever enabled.
