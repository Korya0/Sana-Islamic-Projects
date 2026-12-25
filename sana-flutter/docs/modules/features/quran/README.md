# Quran

> **Last reviewed:** 2026-12-25
> **Status:** Complete (post-review fixes applied)

## Purpose & Scope
- **Goal:** Let users open the full Quran reading experience from the top of the Home screen with shortcuts (start reading, index, bookmarks), customized reader controls (index, fonts, auto-scroll, single-ayah audio, ayah menu), tasmee with microphone permission, and clean return to Home.
- **Out of scope:** Last-read display outside the Quran library, custom ayah-repeat control, expanding tasmee beyond the library flow, Khatmat tracking, Quran help guide dialog («الإرشادات» — removed per developer request), and APK/AAB size delta measurement.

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
- **DI & Routing:** `lib/core/di/features/quran_di.dart`, `lib/core/router/features/quran_router.dart` (mounted first at top of `HomeView` via `app_router.dart`; injects `MicrophonePermissionService` into `QuranView`)
- **Domain:** `lib/features/quran/domain/use_cases/initialize_quran_use_case.dart`
- **Presentation:**
  - `lib/features/quran/presentation/quran_library_shortcut.dart`
  - `lib/features/quran/presentation/cubits/quran/` (`QuranCubit`, `QuranState`)
  - `lib/features/quran/presentation/views/quran_view.dart`
  - `lib/features/quran/presentation/widgets/quran_reading_section.dart`
  - `lib/features/quran/presentation/widgets/reader/` (`QuranLibraryReader` — sole file importing `get`, `QuranReaderStyles`, `QuranTopBarAction`, `MicrophonePermissionSheet`)
- **Android native:** `android/app/src/main/kotlin/com/sana/muslim/app/MainActivity.kt` extends `AudioServiceActivity` (required by `audio_service` in `quran_library`).

## Decisions & Post-Spec Changes
### D-001 (superseded 2026-12-25): Loading indicator in `QuranView`
- **Original decision:** Render an empty scaffold while `QuranLibrary.init` runs.
- **Update (2026-12-25):** Per developer device testing, `QuranView` now renders a centered `AppCircleProgress` during initialization instead of a blank screen, and does **not** preload Quran during app startup in `main.dart`.

### D-002 (2026-12-25): Quran help guide removed
- **Decision:** Removed «الإرشادات» (`QuranHelpDialog`, illustrations, l10n keys, and Home button) per developer request.

### D-003 (2026-12-25): `MainActivity` extends `AudioServiceActivity`
- **Decision:** Updated Android `MainActivity` to inherit `AudioServiceActivity` instead of `FlutterActivity` to resolve `AudioCtrl` initialization error and support background audio controls.

## Follow-ups
- Update Play Store Data Safety note before release (non-blocking).
- Check local Web debug compatibility with `sherpa_onnx`/`record` if Web target is ever enabled.
