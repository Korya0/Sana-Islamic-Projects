# Master plan: Quran

> **Spec:** `spec.md` (approved 2026-12-25)
> **Created:** 2026-12-25
> **Size:** split into phases
> **Split approved by developer:** 2026-12-25

## Needs from the developer first
- [x] Approve vendoring `packages/quran_library` (5.0.1) as-is with all dependencies (no size measurement) — approved 2026-12-25.
- [x] Approve adding `android.permission.INTERNET` (and permissions merged from `quran_library`) — approved 2026-12-25.
- [x] Confirm Home placement (first section at top of `HomeView`) — approved 2026-12-25.
- [x] Approve creating `docs/modules/features/quran/local_library_maintenance.md` — approved 2026-12-25.
- [x] Approve this phase split before planning `P0`.

## Phases
| ID | Phase | Spec lines covered | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|
| P0 | Foundation & Vendored Package | Part 4 (maintenance doc requirement) + shared setup for Parts 1–4 (`packages/quran_library`, `quran_back_arrow.svg`, `pubspec.yaml`, `AndroidManifest.xml`, `lib/core/l10n/app_ar.arb`, route constant) | none | none | `plan-p0.md` | done |
| P1 | Domain, Cubit & Microphone Service | Part 2 (init/error/shortcut logic) + Part 4 (microphone permission service contract & impl) | P0 | none | `plan-p1.md` | planned |
| P2 | Reader View, Home Section & Help Dialog | Part 1 (6 reqs), Part 2 (9 reqs), Part 3 (6 reqs), Part 4 (UI/sheet/tasmee/disposal reqs) | P0, P1 | none | `plan-p2.md` | not planned |
| P3 | Integration, Verification & Docs | Part 5 (Quality assurance: router/DI wiring, Home composition, full tests, README update) | P1, P2 | none | `plan-p3.md` | not planned |

## File ownership
| Phase | Owns (creates and edits) |
|---|---|
| P0 | `packages/quran_library/**`, `assets/svgs/quran_back_arrow.svg`, `docs/modules/features/quran/local_library_maintenance.md`, `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/l10n/app_ar.arb` (+ generated l10n), `lib/core/router/app_routes.dart`, `lib/core/constants/app_assets.dart` |
| P1 | `lib/core/error/failure.dart` (new Failure subclasses), `lib/core/services/microphone/**`, `lib/features/quran/domain/**`, `lib/features/quran/presentation/quran_library_shortcut.dart`, `lib/features/quran/presentation/cubits/**`, `test/core/services/microphone/**`, `test/features/quran/domain/**`, `test/features/quran/presentation/cubits/**`, `test/features/quran/presentation/quran_library_shortcut_test.dart` |
| P2 | `lib/features/quran/presentation/views/**`, `lib/features/quran/presentation/widgets/**`, `lib/core/widgets/` (only minimal shared toolbar/action helpers if not already present), `test/features/quran/presentation/views/**`, `test/features/quran/presentation/widgets/**` |
| P3 | `lib/core/di/**`, `lib/core/router/**` (register route & place `QuranReadingSection` at top of `HomeView`), `test/features/home/**` (update if needed), `docs/modules/features/quran/README.md`, `docs/modules/features/quran/status.md` |

## Shared files (edited only by P0 or P3)
- **P0:** `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/l10n/app_ar.arb` (+ generated l10n), `lib/core/router/app_routes.dart`, `lib/core/constants/app_assets.dart`
- **P3:** `lib/core/di/*`, `lib/core/router/*` (excluding `app_routes.dart`)

## Integration phase
`P3` registers `MicrophonePermissionService`, `InitializeQuranUseCase`, and `QuranCubit` in `GetIt`, adds the Quran reader route to the app router, places `QuranReadingSection` as the first section at the top of `HomeView`, runs `dart format .`, `flutter analyze`, and `flutter test`, and updates feature docs.

## Risks and unknowns
- `flutter pub get` with `packages/quran_library` (`5.0.1`) and `sana-flutter` dependencies (`permission_handler: ^13.1.1`, `go_router: ^18.2.0`, `flutter_bloc: ^9.1.2`, `sdk: ^3.13.3`) -> verify version solving immediately in `P0`.
- `quran_library` internal lint/analysis warnings -> check `flutter analyze` cleanly; isolate any package-internal issues inside `packages/quran_library` analysis scope and log any change in `local_library_maintenance.md`.
- Reusable toolbar widgets (`AppActionToolbar`, `AppIconLabelButton`, `AppActionToolbarDivider`) do not yet exist in `sana-flutter/lib/core/widgets/` -> inspect existing `core/widgets` in `P2` and reuse/add minimal shared helpers matching `sana-flutter` tokens.
- Web local debug compatibility with `sherpa_onnx`/`record` -> out of shipped scope (Android only).
