# Plan P2: Qibla UI, Help Dialog & Home Integration

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 (Home entry & state views), Part 2 (dial, guidance card, haptics, help dialog), Part 3 (a11y, RTL, theme, reduce-motion), Part 4 (widget/integration tests)
> **Approved by developer:** yes (2026-12-18)

## Needs first
- [x] P1 completed (`QiblaEntity`, `QiblaCalculator`, `QiblaRepositoryImpl`, `QiblaCubit`, `QiblaState`).

## Owns
`lib/features/qibla/presentation/views/**`, `lib/features/qibla/presentation/widgets/**`, `lib/core/di/features/qibla_di.dart`, `lib/core/di/service_locator.dart`, `lib/core/router/features/qibla_router.dart`, `lib/core/router/app_router.dart`, `test/features/qibla/presentation/views/**`, `test/features/qibla/presentation/widgets/**`, `integration_test/qibla_test.dart`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Build `QiblaCompassDial` (`CustomPaint` dial + Kaaba indicator), `QiblaMessageCard` (throttled guidance + haptic feedback), and `QiblaLoadingSkeleton` | Part 2 (dial, guidance, haptics) & Part 3 (Semantics, reduce-motion, theme) | `flutter test test/features/qibla/presentation/widgets/` | M |
| 2 | Build `QiblaHelpDialog` (3-step animated help + first-time persistence) and `QiblaView` (all 6 states: loading, permission, denied, failed, unsupported, compass) | Part 1 (all states), Part 2 (help dialog & lifecycle), Part 3 (RTL, 2.0x text scale) | `flutter test test/features/qibla/presentation/views/` | M |
| 3 | Build `QiblaHomeSection` (simple card below Adhkar in `HomeView`), wire `qibla_di.dart` + `qibla_router.dart` in `service_locator.dart` and `app_router.dart`, add integration test (`integration_test/qibla_test.dart`) | Part 1 (Home entry), Part 4 (integration tests & full suite) | `dart format . && flutter analyze && flutter test` | M |

## Checkpoint
`dart format .`, `flutter analyze` (zero warnings), and full `flutter test` pass; Home shows the Qibla card below Adhkar and opens the Qibla flow.
