# Project specifics

Loaded every session. Fill in per project; keep it short. Anything here overrides the Global standards; every override carries a reason.
Fixed for every project (do not ask): Cubit/Bloc, GetIt, go_router, Clean Architecture feature-first, `View` naming, gen-l10n from the start.

Playbook version copied from: local copy on 2026-12-13 from `C:\Users\mahmo\Downloads\f\playbook\template` (unpublished)

## Identity
- App name / bundle id: **سَـنَـا** / Android `com.sana.muslim.app` (iOS: not shipped)
- Platforms shipped: [x] Android  [ ] iOS  [ ] Web  [ ] Desktop
  - Web is a **local-only** run/debug platform (sometimes faster than the emulator). `/web/` is gitignored: never commit it, never ship it.
- Minimum OS versions: Android `minSdk 24` (Flutter default for this project)
- Flutter / Dart version (pinned): Flutter 3.47.4 / Dart 3.13.3 (the SDK that scaffolded this project)
- Shipped languages (default first): [x] ar  [ ] en — Arabic only for v1, default `ar`, RTL: yes

## Per-project decisions
| Topic | Choice | Reason |
|---|---|---|
| Backend / Firebase | none currently — decision deferred | Owner has not decided yet (Supabase or no backend, later) |
| HTTP client | Dio, but only when a backend exists; none now | No backend yet |
| JSON / models | manual, no codegen (no build_runner / json_serializable / freezed) | Simplicity for v1 |
| Local storage | Hive via `HiveLocalStorage` behind the `LocalStorage` abstraction (active now for theme/locale persistence; feature data adds its own keys/boxes when needed) | Owner choice |
| Themes | light + dark with `ThemeCubit` (`Cubit<ThemeMode>` enum state, defaults to system until a settings UI switches it); persistence only via the `LocalStorage` abstraction backed by Hive | Owner choice |
| Fonts (cover every shipped script) | Cairo variable font (UI) + AmiriQuran (Quranic text) | Actual font files found in the previous app assets; UthmanTaha file was not present there — add it later if wanted |
| Generated files committed? | `pubspec.lock` + gen-l10n output: yes. Other generated output: no (gitignored) | Reproducible builds; generated output elsewhere only adds diff noise |
| Route isolation | app-layer only (single main router) | Owner choice, simplicity |
| Optional widget test for no-needless-scroll | yes — enabled | Owner agreed after explanation; pattern in `ui.md` |

## Design tokens (values)
Source (proposed palette, values recorded here; Dart files not copied into `lib/` yet):
`C:\Users\mahmo\Downloads\app_colors_common.dart`, `colors_light.dart`, `colors_dark.dart`

- Seed/primary color: light `#2E7D32`, dark `#D4AF37` | secondary: light `#246B3B`, dark `#18624B` | error: `#D32F2F` (dark error text `#EF5350`)
- Common: success `#2E7D32`, info `#1976D2`, black `#000000`, white `#FFFFFF`
- Light: scaffold `#F5F6F8`, secondary scaffold `#FFFFFF`, text primary `#000000`, text secondary `#667085`, text disabled `#BBBEC3`, surface selected `#EAF6EC`, surface disabled `#F0F1F3`, divider `#E5E7EB`
- Dark: scaffold `#000000`, secondary scaffold `#1C1C1E`, text primary `#FFFFFF`, text secondary `#9CA3AF`, text disabled `#585F67`, surface selected `#24251F`, surface disabled `#161719`, divider `#303238`, border brand `#E6C85A`
- Spacing scale: 4, 8, 12, 16, 24, 32   Radius scale: 8, 12, 16, 24
- Breakpoints (compact / medium / expanded): mobile only currently — no breakpoints yet
- Text scaling: free within one central clamp at the app root (min 0.8 / max 2.0, applied once). Never lock text to 1.0 and never set per-widget min/max. Screens must hold up at 2.0 (tested); reading/Quran text lives in scrollables that grow with it.
- Figma file link: none — no Figma; code-first with the tokens above
- Figma deviations that always apply: none; directional geometry everywhere

**Screen padding tokens (mandatory on every screen, no exceptions):**
- `screenPaddingX` = 16 — horizontal padding on both sides of every screen body, so cards and text never stick to the screen edges. For scrollables it is applied **inside** the scroll (start/end content padding), never as an outer wrapper around a horizontally scrolling area: a sideways scroll viewport stays full-bleed and its content padding is `start/end = screenPaddingX`, so the first item aligns with the rest of the screen at rest and the last item clears the far edge.
- `AppPadding.screenBottom` — defined **once** inside the core token definition as `MediaQuery.viewPaddingOf(context).bottom + 16`; screens and widgets use the token name only, never compute `MediaQuery` insets themselves. Minimum space below fixed bottom content and after the last item of a scrollable, so content always sits above the gesture bar / 3-button navigation on any device. The 16 is a gap above the system bar, not a total height. If a screen owns a bottom bar, the bar consumes the inset and this clearance still applies above it.
- Scroll no-clipping rule: scrollable content carries its own insets inside the scroll — top inset (`MediaQuery.paddingOf(context).top` or `SliverSafeArea`) so the first card is never cut off under the status bar when scrolled to the top, `screenPaddingX` as start/end content padding on the sides, and `AppPadding.screenBottom` after the last item. Never wrap a scrollable in `SafeArea` (see `ui.md`).

## Commands
```
Run:        flutter run        (Android device/emulator)
Web debug:  flutter run -d chrome   (local only, /web/ is gitignored, never shipped)
Codegen:    none (manual models; gen-l10n via the Flutter tool when l10n is introduced)
Flavors:    none currently (single environment; config later via --dart-define if a backend is decided)
Build:      see the Build and Release skill (ship AAB to Google Play)
```
(Format, analyze, test are in `AGENTS.md`.)

## Dependencies in use
Foundation only (added by the scaffolding skill, verified on pub.dev): `flutter_localizations` (SDK), `go_router`, `flutter_bloc` (Cubit), `get_it`, `hive_flutter` (LocalStorage; re-exports Hive), `logger` (PrettyPrinter behind `AppLogger`), `toastification` (AppToast); dev: `integration_test` (SDK), `flutter_lints`, brand-asset generators. Everything else enters per feature, with owner approval, after verifying the package on pub.dev.

## Environments and config
Single environment for now. Release signing secrets stay local only: `android/key.properties` (gitignored) points to the upload keystore outside the repo at `D:/flutter_workspace/flutter_Projects/new-release-key.jks`. Never commit secrets.

## Testing
Unit + widget + integration tests (`integration_test/app_test.dart` smoke test included). No golden tests. Manual check on a real device per feature. The no-needless-scroll widget test is enabled (assert `extentAfter == 0` for fitting content with a scrollable present, and `extentAfter > 0` for tall content — pattern in `ui.md`).

## Languages
Code comments, docs, and git commit messages (English, conventional `feat/fix/...`). Conversation with the owner may be Arabic.

## Git specifics
Stay on the current branch (`initialize-repo`) for now. No commits until the owner explicitly asks; never push (see `AGENTS.md` boundaries).

## V1 scope (feature names only; details per feature in requirements sessions)
Quran, Tasmee (تسميع), Khatmah (ختمات), Adhkar, Tasbih, Qibla, NamesOfAllah (أسماء الله الحسنى), SalatAlaNabi (الصلاة على النبي), IslamicLibrary, PrayerTimes, Adhan, Zakat

## Domain terminology (if any)
One name per concept, used in code and docs:
`Quran` (no hamza), `Dhikr` (single) / `Adhkar` (plural), `Tasbih`, `Tasmee`, `Khatmah` (single) / `Khatmat` (plural), `Qibla`, `Prayer` (a single prayer) vs `PrayerTimes` (its times), `Adhan`, `SalatAlaNabi`, `Zakat`, `IslamicLibrary`

## Overrides
- `Override: Web as a shipped platform` -> local-only run/debug platform, `/web/` gitignored, never committed or shipped -> sometimes faster than the emulator for quick checks and debugging
- `Override: templates assuming a backend/codegen` -> no backend decision and no build_runner codegen yet; manual models -> owner decision for v1 simplicity
- `Override: repository reads returning a bare entity` -> `AdhkarSettingsRepository.readSettings` returns `ReadingSettings` (defaults on any failure), not `Result` -> a read never fails from the caller's point of view; writes still return `Result`
- `Override: one DI file per feature` -> every feature with DI registrations gets `core/di/features/<feature>_di.dart` + a `setup<Feature>Dependencies(getIt)` call, even at/below the architecture.md "more than about 4" threshold (`names_of_allah` = 3, `qibla`/`quran` = 4); `service_locator.dart` keeps core infrastructure services plus `initDependencies` -> consistent feature isolation and discoverability; the threshold is a floor for splitting, not a ceiling. Core services in `core/services/` (even ones currently consumed by a single feature, e.g. microphone) are registered in `service_locator.dart` alongside location/notifications/storage.

## Known gotchas (add a line each time an agent fails the same way)
- Edge-to-edge system bars: keep status/navigation bar colors transparent and also set `systemNavigationBarDividerColor` transparent + `systemNavigationBarContrastEnforced`/`systemStatusBarContrastEnforced` to `false` in the root `AnnotatedRegion<SystemUiOverlayStyle>`; otherwise Android may draw a contrast scrim behind the nav bar (shows as a faint tint in dark mode, especially with 3-button nav).
- `maxLines`/`minLines` in widgets are always `AppConstants` tokens (`max1`/`max2`/`max3`/`max5`), never raw numbers (`code-style.md` literal rule).
- versionCode must be higher than the last published release (5) and increase on every upload; currently `1.0.0+6`.
- Release signing reads the local `android/key.properties`; the upload keystore lives outside the repo. Never move it into the repo or commit it.
- `MainActivity.kt` package and folder must match the namespace `com.sana.muslim.app`.
- Measured release sizes (fresh builds 2026-12-20, superseding earlier ~42/~15 MB figures): universal APK 63.6 MB; split APKs arm64-v8a 26.3 MB, armeabi-v7a 24.0 MB, x86_64 27.7 MB. Ship the AAB; Google Play delivers per-ABI splits, so the per-ABI figure is the operative per-user download size.
- `/web/` is gitignored local-only; do not commit it by accident, and guard any `dart:io` usage before web runs.
- Brand assets generate from `assets/native/` sources (launcher icon pair mode: light set + night-qualified dark adaptive/monochrome set; splash light/dark pair with Android 12 block; web icons/splash generated locally only and gitignored; colors are theme tokens). Re-run `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` after changing sources; pair-mode procedure is in the scaffolding skill's `icon-splash.md`.
