# Plan P1: Qibla Domain, Data & Cubit

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 (hardware & permission flow logic), Part 2 (bearing calculation, compass stream, lifecycle), Part 4 (unit tests)
> **Approved by developer:** yes (2026-12-18)

## Needs first
- [x] P0 completed (`geolocator`, `sensors_plus`, `permission_handler`, `LocationService`, `app_ar.arb`).

## Owns
`lib/core/utils/angle_utils.dart`, `lib/features/qibla/domain/**`, `lib/features/qibla/data/**`, `lib/features/qibla/presentation/cubits/**`, `test/features/qibla/domain/**`, `test/features/qibla/data/**`, `test/features/qibla/presentation/cubits/**`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add `AngleUtils` (`normalize`, `shortestTurn`), `QiblaTolerances`, `QiblaEntity`, `CompassSensorData`, `QiblaRepository` contract, and `CalculateQiblaDirection` / bearing calculator + unit tests | Part 2 (local Qibla bearing & tolerances) | `flutter test test/features/qibla/domain/` | S |
| 2 | Implement `CompassLocalDataSourceImpl` (tilt-compensated, low-pass smoothed magnetometer + accelerometer), `LocationLocalDataSourceImpl`, and `QiblaRepositoryImpl` + unit tests | Part 1 & 2 (sensor check, compass stream, location updates) | `flutter test test/features/qibla/data/` | M |
| 3 | Implement `QiblaState` and `QiblaCubit` (initialize, permission flow, tracking, lifecycle pause/resume, `isClosed` guards) + unit tests | Part 1 & 2 (all state transitions & battery pause/resume) | `flutter test test/features/qibla/presentation/cubits/` | M |

## Checkpoint
`dart format .`, `flutter analyze` (zero issues), and all P1 unit tests (`test/features/qibla/domain/`, `data/`, `presentation/cubits/`) pass.

## Handed to the integration phase
`qibla_di.dart` registration (wired in P2).
