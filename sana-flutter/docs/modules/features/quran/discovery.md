# Discovery: Quran

> **Date:** 2026-12-25
> **Mode:** Light
> **Stage:** C Specify (all Stage B items confirmed by developer)

Working document. After the spec is approved, `spec.md` is the source of truth; this stays as history.

## Inputs
Source project: `D:\flutter_workspace\flutter_Projects\muslim_app`
- Feature code: `lib/features/quran/` (`initialize_quran_use_case.dart`, `quran_cubit.dart`, `quran_state.dart`, `quran_library_shortcut.dart`, `quran_view.dart`, `quran_reading_section.dart`, `quran_help/` 5 files)
- Router & DI: `lib/core/router/features/quran_router.dart`, `lib/core/di/features/quran_di.dart`
- Microphone permission service: `lib/core/services/microphone/` (4 files: interface, impl, `microphone_platform.dart`, `permission_handler_microphone_platform.dart`)
- Vendored local package: `packages/quran_library` (version `5.0.1`, upstream `https://github.com/alheekmahlib/quran_library`, ~76 MB total: 74.2 MB `assets/`, 1.64 MB `lib/`)
- App asset: `assets/svgs/quran_back_arrow.svg`
- Existing docs in `muslim_app`:
  - `docs/modules/features/quran/spec.md`
  - `docs/modules/features/quran/README.md`
  - `docs/modules/features/quran/local_library_maintenance.md`

Target project rules (`c:\Sana-Islamic-Projects\sana-flutter`):
- `.agents/standards/project.md`, `docs/decisions.md`, `docs/backlog.md`, `docs/modules/README.md`
- Arabic only (`ar`, RTL), `gen-l10n` from the start (no `AppStrings` — use `context.l10n`)
- Clean Architecture feature-first, Cubit/Bloc, GetIt, single app-layer `go_router`, `View` naming
- Screen padding tokens (`AppSpacing.s16` / `AppPadding.screenBottom`), `AppConstants` tokens for `maxLines`/`minLines`
- Android shipped (`minSdk 24`), Web is local-only debug (gitignored, never shipped)
- Current dependencies in `sana-flutter`: already has `just_audio: ^0.10.6`, `permission_handler: ^13.1.1`, `flutter_bloc`, `get_it`, `go_router`, `hive_flutter`, `toastification`, `solar_icons_flutter`, `flutter_islamic_icons`, `skeletonizer`, `logger`
- Does **NOT** yet have: `quran_library`, `get`, `flutter_svg`, `record`, `sherpa_onnx`, `dio`, `connectivity_plus`, `audio_service`, `get_storage`, `arabic_justified_text`, `archive`, `flutter_scale_kit`, `html`, `just_audio_media_kit`, `path`, `path_provider`, `rxdart`, `preload_page_view`

## Constraints
| Constraint | Rules out | Requires |
|---|---|---|
| Arabic only for v1 (`ar`, RTL) | Multi-language switcher inside the Quran feature | All host-app strings in `lib/l10n/app_ar.arb` via `gen-l10n`; RTL layout everywhere |
| No backend for v1 | Cloud sync of bookmarks/last-read, server-hosted custom API | Reading & local bookmarks work offline; external audio/fonts/model downloads hit upstream CDNs only when the user triggers them |
| Single app-layer GoRouter (`lib/core/router/`) | Separate feature router file exported as an independent router | Register the Quran reader route directly in the main router (matching existing `sana-flutter` pattern) |
| Cubit/Bloc + GetIt + Clean Architecture | Using GetX for *app-level* state management | `QuranCubit`, `InitializeQuranUseCase`, `MicrophonePermissionService` wired via GetIt (GetX lives only inside `quran_library` and is touched minimally in the reader adapter) |
| Vendored package with tracked patch log | Using hosted `quran_library` from pub.dev or silently editing package files | Copy `packages/quran_library` locally, add `path: packages/quran_library`, and create a dedicated maintenance doc in `docs/modules/features/quran/local_library_maintenance.md` logging every local patch |
| Android shipped (`minSdk 24`); Web local-only debug | Shipping Web or iOS | Verify Android manifest permissions/services; note any Web incompatibility clearly |
| Design tokens & shared core widgets | Hardcoded colors, raw `maxLines`, duplicated permission sheets/dialogs | Reuse `sana-flutter` theme tokens, `AppDialog`, `AppBottomSheet`, `AppSheetHeader`, `AppDivider`, `AppStateContent`, `AppToast`, `AppIconButton`, `AppCard` (promote any needed shared widget like `AppActionToolbar` / `AppIconLabelButton` / `AppActionToolbarDivider` to `core/widgets` only if needed) |
| No new deps without owner approval & pub.dev verification | Silently adding transitive or direct packages | Owner approves `quran_library` local path dependency + its transitive deps (and `get` / `flutter_svg` if imported directly by host app) |

## Candidate features
| ID | Feature | Category | Why | Effort | Depends on | Verdict | Reason |
|---|---|---|---|---|---|---|---|
| C-01 | Vendored `packages/quran_library` (v5.0.1) with all existing local patches | Core | Provides Mushaf rendering, index, search, bookmarks, tafsir, fonts, auto-scroll, audio, tasmee | M | Owner approval on deps & size | In | Approved as-is without size measurement (2026-12-25) |
| C-02 | New maintenance doc `docs/modules/features/quran/local_library_maintenance.md` recording every patch, upstream version, and upgrade procedure | Operational | Explicitly requested so future upstream updates can be merged safely | S | C-01 | In | Explicitly requested by developer (2026-12-25) |
| C-03 | Home «قراءة القرآن» section with 4 actions: «ابدأ القراءة», «الفهرس», «الفواصل», «إرشادات» | Core | Matches `muslim_app` entry point on Home | S | C-01, C-04 | In | Placed first at top of `HomeView` (2026-12-25) |
| C-04 | Quran reader route (pushed over shell, hides bottom bar if present) with `QuranCubit` + `InitializeQuranUseCase` + inline error/retry + no app-owned loading skeleton (D-001) | Core | Core reading experience & clean initialization/error handling | M | C-01 | In | Approved with UX preserved (2026-12-25) |
| C-05 | Customized reader top bar: «رجوع» with `quran_back_arrow.svg`, «الفهرس», «الخطوط», «تسميع مفعل/معطل», «التمرير مفعل/معطل», dividers, hidden built-in menu & Tajweed buttons | Core | Exact toolbar UX from `muslim_app` using `QuranMenuController` & `QuranLibraryIcon` | M | C-01, C-04 | In | Approved with UX preserved (2026-12-25) |
| C-06 | Shortcut entry (`QuranLibraryShortcut`: index, search, bookmarks) resolved by tab count (3-tab full bar vs 2-tab single-surah bar) | Expected | Lets Home actions open the right library menu tab reliably | S | C-04 | In | Approved with UX preserved (2026-12-25) |
| C-07 | Index surah-number SVG tinted with app primary color & contrast-safe numeral; bookmark groups with items open expanded with RTL left-facing chevron | Expected | Visual consistency in light & dark themes | S | C-01 | In | Approved with UX preserved (2026-12-25) |
| C-08 | Ayah selection overlay with compact Arabic labels («صوت», «تفسير», «نسخ», «الفواصل»), no caption clipping, divider before bookmark colors | Expected | Exact ayah menu UX from `muslim_app` | S | C-01 | In | Approved with UX preserved (2026-12-25) |
| C-09 | Single-ayah audio playback where bottom audio slider appears only after ayah playback is requested and clears when deselected or leaving reader | Expected | Prevents accidental audio bar pop-up on normal taps | S | C-01, C-04 | In | Approved with UX preserved (2026-12-25) |
| C-10 | Auto-scroll toggle in reader top bar, auto-stopped on leaving reader | Expected | Prevents background ticker outliving the route | S | C-01, C-04 | In | Approved with UX preserved (2026-12-25) |
| C-11 | Fonts download dialog styled with `sana-flutter` theme tokens | Expected | Reuses library fonts download with consistent theming | S | C-01, C-04 | In | Approved with UX preserved (2026-12-25) |
| C-12 | Three-page `QuranHelpDialog` (ayah long-press, tasmee, auto-scroll illustrations) opened from «إرشادات» | Expected | Exact onboarding/help flow from `muslim_app` | M | C-03 | In | Approved with UX preserved (2026-12-25) |
| C-13 | Microphone permission layer (`core/services/microphone/`: interface, impl, platform abstraction using `permission_handler`) + permission rationale / permanently-denied bottom sheet with app-settings return recheck | Core | Required by Tasmee mode; reuses `permission_handler` already in `sana-flutter` | M | C-01, C-04 | In | Approved with permissions added (2026-12-25) |
| C-14 | Tasmee offline-only settings & compact action captions (migrates saved server engine to local `sherpa_onnx`, auto-starts recording after download from mic action) | Core | Exact Tasmee UX from `muslim_app` | S | C-01, C-13 | In | Approved with UX preserved (2026-12-25) |
| C-15 | Clean disposal on leaving reader (stops auto-scroll, exits tasmee, stops active audio without booting `AudioCtrl` if absent) | Core | Prevents orphaned audio/mic/ticker sessions | S | C-04, C-09, C-10, C-14 | In | Approved with UX preserved (2026-12-25) |
| C-16 | Unit & widget tests matching `sana-flutter` conventions (use case, cubit, shortcut, microphone service, reader view, home section, no-needless-scroll) | Operational | Matches project testing standard | M | C-03..C-15 | In | Matches project testing rules (2026-12-25) |

## Implications
- **App size & dependencies (`quran_library`):** Vendoring `packages/quran_library` adds **74.2 MB** of raw assets (mostly `assets/fonts/quran_fonts_qfc4/` + tafsir gzips) plus **1.64 MB** of Dart code. In addition, its `pubspec.yaml` declares direct exact dependencies on `sherpa_onnx: 1.13.8` and its native Android binaries (`arm64`, `armeabi`, `x86`, `x86_64`), `record: ^7.1.1`, `dio: ^5.11.1`, `connectivity_plus: ^7.3.1`, `audio_service: ^0.18.19`, `get: ^4.7.3`, `get_storage: ^2.1.1`, `flutter_svg: ^2.3.0`, `arabic_justified_text: ^1.0.4`, `archive: ^4.3.0`, `flutter_scale_kit: ^2.0.2`, `html: ^0.15.7`, `just_audio_media_kit: ^2.1.0`, `path: ^1.9.1`, `path_provider: ^2.1.6`, `rxdart: ^0.28.0`, `preload_page_view: ^0.2.0`. This will **significantly increase** the release AAB/per-ABI APK size compared to the current 26.3 MB `arm64-v8a` split (`unverified` exact delta until measured on a fresh release build).
- **Android permissions & foreground service:** `packages/quran_library/android/src/main/AndroidManifest.xml` merges `RECORD_AUDIO`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, plus `AudioService` & `MediaButtonReceiver`. Also `sana-flutter`'s `android/app/src/main/AndroidManifest.xml` currently does **NOT** declare `android.permission.INTERNET`! Without `INTERNET`, downloading Quran fonts, streaming ayah audio, and downloading the offline Tasmee ONNX model will fail on release Android builds (`unverified` if any plugin adds it in debug only — must add explicitly to app manifest if online features are enabled).
- **Version constraints compatibility:** `sana-flutter` uses `sdk: ^3.13.3` and `just_audio: ^0.10.6`, which matches `quran_library`'s `just_audio: ^0.10.6`. Both `flutter_lints: ^6.0.0` match. `quran_library` uses `get: ^4.7.3`, which the host app only imports in `quran_view.dart` (`Obx`, `Get.isRegistered`, `Get.find`).
- **Missing core widgets / conventions in `sana-flutter`:** `muslim_app` used `AppStrings`, `AppSize`, `AppIcons`, `AppActionToolbar`, `AppActionToolbarDivider`, `AppIconLabelButton`, and `AppStateView.microphonePermission` / `microphoneDenied`. In `sana-flutter`, strings live in `lib/l10n/app_ar.arb` (`context.l10n`), spacing/sizes live in `AppSpacing` / `AppRadius`, overlays use `AppDialog` / `AppBottomSheet` / `AppSheetHeader` / `AppToast`, and states use `AppStateContent`.
- **Single-file / anti-duplication rules:** We should keep the microphone permission sheet aligned with `sana-flutter`'s existing permission sheet pattern (from adhkar/tasbih/qibla) instead of duplicating a hand-rolled sheet layout.
- **No `dart:io` on Web:** `quran_library` and `sherpa_onnx`/`record` target mobile primarily; local Web debug checks may require verifying compatibility (`unverified` until tested).

## Conflicts
| Conflict | Alternatives (trade-offs) | Recommended | Decision |
|---|---|---|---|
| **Missing `INTERNET` permission in `sana-flutter` manifest** vs `quran_library` audio streaming, font download, and Tasmee model download | (1) Add `INTERNET` permission to app manifest (enables streaming audio, QCF4 font download, Tasmee model download; changes Play Data Safety slightly); (2) Keep offline-only without `INTERNET` (breaks audio playback, font download, and Tasmee model download since none are bundled) | (1) Add `INTERNET` permission to `android/app/src/main/AndroidManifest.xml` | Approved (add required permissions) |
| **GetX (`get`) and `flutter_svg` in `quran_library`** vs `sana-flutter`'s minimal dependency set & Cubit-only rule | (1) Add `get` + `flutter_svg` as direct dependencies only for the `quran_view.dart` adapter (`Obx`, `Get.isRegistered`, `Get.find`) and keep all app state in Cubit; (2) Refactor `quran_library` internally to remove GetX (massive fork diff, breaks upstream upgrades) | (1) Allow `get` strictly inside the `quran_view.dart` adapter to keep upstream merges clean | Approved (keep UX & adapt to project rules) |
| **Tasmee / `sherpa_onnx` native binaries & `RECORD_AUDIO`** vs app size & Play Data Safety | (1) Bring full `packages/quran_library` with Tasmee & mic code as-is (matches `muslim_app` exactly, larger AAB/APK); (2) Strip `sherpa_onnx`/`record` from package (smaller binary, heavy patch maintenance, drops Tasmee) | (1) Keep full package + Tasmee + mic code (matches user request) and measure exact AAB/split delta before release | Approved as-is without size measurement |
| **Direct `AppStrings`/`AppSize`/`AppActionToolbar` copy** vs `sana-flutter` rules (`gen-l10n`, `AppSpacing`, `core/widgets`) | (1) Adapt to `sana-flutter` conventions (`context.l10n`, `AppSpacing`, `AppConstants`, existing `core/widgets`, single `app_router.dart`); (2) Copy `muslim_app` conventions verbatim (violates project rules) | (1) Adapt strictly to `sana-flutter` rules while keeping identical visible UI and behavior | Approved |

## Platform differences
| Topic | Android | iOS | Web / Desktop | Choice (same / degrade / specific) |
|---|---|---|---|---|
| Quran reading, index, search, bookmarks, tafsir | Supported | Not shipped | Local debug only (`unverified` with `quran_library` 5.0.1 + `sherpa_onnx`) | Android shipped; Web unverified |
| Microphone permission & Tasmee ONNX (`sherpa_onnx`) | Supported via `permission_handler` + `RECORD_AUDIO` + native `.so` libs | Not shipped | Not supported / degraded (`unverified`) | Android only; hide/degrade gracefully if tested on Web |
| Audio foreground service (`audio_service`) | Supported via `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | Not shipped | Not applicable | Android only |

## Content, legal, privacy
- **Quran text accuracy:** Comes verbatim from `quran_library` v5.0.1 (Medina Mushaf, Hafs an Asim). Must **never** be modified or generated by the agent. Any text/tafsir content verification remains with the developer / upstream source.
- **License / Attribution:** Preserve `packages/quran_library/LICENSE` and `packages/quran_library/NOTICE` verbatim when vendoring.
- **Google Play / Privacy:** Adding `RECORD_AUDIO` (for Tasmee) and `INTERNET` (for ayah audio streaming, font download, Tasmee model download) requires updating the Google Play Data Safety / app permissions declarations before release (audio is processed on-device via `sherpa_onnx`, not sent to a developer server; `unverified` against upstream `quran_library` code until confirmed in Stage B/implementation).

## Gap check
| # | Finding | Class (Blocker / Ask / Assume / Note) | Proposed default | Resolution |
|---|---|---|---|---|
| 1 | `sana-flutter/android/app/src/main/AndroidManifest.xml` does not have `INTERNET` permission, required for ayah audio, font downloads, and Tasmee model download | Blocker | Add `android.permission.INTERNET` | Resolved (approved 2026-12-25) |
| 2 | `packages/quran_library` adds `get`, `flutter_svg`, `record`, `sherpa_onnx` (1.13.8 native binaries), `dio`, `audio_service`, etc., plus 74.2 MB assets — needs owner approval per `project.md` | Ask | Approve vendoring as-is, measure release AAB/split size after integration | Resolved (approved as-is without size measurement, 2026-12-25) |
| 3 | `muslim_app` also has `assets/svgs/quran_back_arrow.svg` and `docs/modules/features/quran/local_library_maintenance.md` | Note | Copy `quran_back_arrow.svg` and create/adapt `local_library_maintenance.md` | Resolved (approved 2026-12-25) |
| 4 | `sana-flutter`'s `HomeView` currently receives `sections` from `app_router.dart`; exact placement of «قراءة القرآن» relative to Adhkar/Tasbih/NamesOfAllah/Qibla sections needs confirmation | Ask | Put «قراءة القرآن» as the first section at the top of Home (matching `muslim_app`) | Resolved (first section on Home, 2026-12-25) |
| 5 | `sana-flutter` uses `AppSpacing` / `context.l10n` / `AppStateContent` instead of `AppSize` / `AppStrings` / `AppStateView` | Assume | Adapt all ported code to `sana-flutter` conventions with identical Arabic UI copy | Resolved (approved 2026-12-25) |

## Questions
1. هل نوافق على نقل `packages/quran_library` (إصدار `5.0.1`) بالكامل كما هي بتبعياتها (`sherpa_onnx: 1.13.8`, `record`, `audio_service`, `dio`, `get`, `flutter_svg`, إلخ — ~74.2 MB أصول + باينري ONNX) مع قياس حجم الـ APK/AAB بعد الدمج؟ **(الافتراضي الموصى به: نعم)**
2. هل نضيف صلاحية `android.permission.INTERNET` في `AndroidManifest.xml` لتشغيل تحميل الخطوط وتشغيل صوت الآيات وتحميل موديل التسميع المحلي (أونلاين فقط عند طلب المستخدم، بدون باك إند خاص بنا)؟ **(الافتراضي الموصى به: نعم)**
3. ما مكان قسم «قراءة القرآن» في الشاشة الرئيسية `HomeView` مقارنة بالأقسام الموجودة حاليًا (الأذكار، التسبيح، إلخ)؟ **(الافتراضي الموصى به: أول قسم في أعلى الشاشة الرئيسية)**
4. هل نُبقي كل تفاصيل تجربة المستخدم من `muslim_app` كما هي (الشريط العلوي: رجوع/الفهرس/الخطوط/تسميع/تمرير تلقائي، نافذة المساعدة 3 صفحات `QuranHelpDialog`، التسميع المحلي فقط، عدم إظهار skeleton من التطبيق أثناء التهيئة D-001، قائمة الآية المختصرة) مع تكييف الكود لقواعد `sana-flutter` (`gen-l10n`, `AppSpacing`, `AppConstants`, `core/widgets`)؟ **(الافتراضي الموصى به: نعم)**
5. هل نضع ملف توثيق تعديلات الباكدج في `docs/modules/features/quran/local_library_maintenance.md` (بنفس مكان `muslim_app`) مع تسجيل كل تعديل حالي ومستقبلي وإجراءات الترقية؟ **(الافتراضي الموصى به: نعم)**
