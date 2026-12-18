# Master plan: Qibla

> **Spec:** `spec.md`
> **Created:** 2026-12-18
> **Size:** split into phases
> **Split approved by developer:** yes (2026-12-18)

## Needs from the developer first
- [x] Packages (`geolocator`, `sensors_plus`, `permission_handler`) and Android permissions (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `VIBRATE`) approved on 2026-12-18 (exact pub.dev versions to be verified in P0).
- [x] Home entry placement (simple card below Adhkar in `HomeView`) approved on 2026-12-18.

## Phases
| ID | Phase | Spec lines covered | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|
| P0 | Foundation & Shared Location | Foundation for Part 1, Part 2, Part 3 (packages, permissions, `LocationService`, shared utils & l10n keys) | none | none | `plan-p0.md` | done |
| P1 | Qibla Domain, Data & Cubit | Part 1 (hardware & permission flow logic), Part 2 (bearing calculation, compass stream, lifecycle), Part 4 (unit tests) | P0 | none | `plan-p1.md` | planned |
| P2 | Qibla UI, Help Dialog & Home Integration | Part 1 (Home entry & state views), Part 2 (dial, guidance card, haptics, help dialog), Part 3 (a11y, RTL, theme, reduce-motion), Part 4 (widget/integration tests) | P1 | none | `plan-p2.md` | not planned |

## File ownership
| Phase | Owns (creates and edits) |
|---|---|
| P0 | `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/services/location/**`, `lib/core/services/storage/storage_keys.dart`, `lib/core/l10n/app_ar.arb`, `test/core/services/location/**` |
| P1 | `lib/features/qibla/domain/**`, `lib/features/qibla/data/**`, `lib/features/qibla/presentation/cubits/**`, `test/features/qibla/domain/**`, `test/features/qibla/data/**`, `test/features/qibla/presentation/cubits/**` |
| P2 | `lib/features/qibla/presentation/views/**`, `lib/features/qibla/presentation/widgets/**`, `lib/core/di/features/qibla_di.dart`, `lib/core/di/service_locator.dart`, `lib/core/router/features/qibla_router.dart`, `lib/core/router/app_router.dart`, `test/features/qibla/presentation/views/**`, `test/features/qibla/presentation/widgets/**`, `integration_test/qibla_test.dart` |

## Shared files (edited only by Foundation or Integration)
`pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/di/service_locator.dart`, `lib/core/router/app_router.dart`, `lib/core/l10n/app_ar.arb`, `lib/core/services/storage/storage_keys.dart`.

## Integration phase
Handled at the end of P2 (wires `qibla_di.dart`, `qibla_router.dart`, Home entry card below Adhkar, runs full test suite and integration tests).

## Risks and unknowns
- Magnetometer/GPS streams on Web debug or emulators without sensors -> P1/P2 handle unavailable/timeout gracefully with `QiblaUnsupported` state and mocked streams in tests.
- High-frequency sensor updates causing excessive UI rebuilds -> P1/P2 apply low-pass smoothing + 300ms text throttling + `RepaintBoundary` on the compass dial.
