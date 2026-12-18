# Plan P0: Foundation & Shared Location

> **Master plan:** `plan.md`
> **Spec lines covered:** Foundation for Part 1, Part 2, Part 3
> **Approved by developer:** yes (2026-12-18)

## Needs first
- [x] Packages & permissions approved; verified on pub.dev (2026-12-18): `geolocator: ^14.2.0`, `sensors_plus: ^7.1.1`, `permission_handler: ^13.1.1`.

## Owns
`pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/services/location/**`, `lib/core/services/storage/storage_keys.dart`, `lib/core/l10n/app_ar.arb`, `test/core/services/location/**`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add `geolocator: ^14.2.0`, `sensors_plus: ^7.1.1`, `permission_handler: ^13.1.1` to `pubspec.yaml` and run `flutter pub get` | Part 1 & 2 (sensor/location access) | `flutter pub get && flutter analyze` | S |
| 2 | Add `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, and `VIBRATE` permissions to `AndroidManifest.xml` | Part 1 & 2 (location & haptics) | `flutter analyze` | S |
| 3 | Add `LocationService` + `GeolocatorLocationService` in `lib/core/services/location/` with unit tests | Part 1 & 2 (GPS coordinates & permission checks) | `flutter test test/core/services/location/` | M |
| 4 | Add `StorageKeys.qiblaHelpSeen` and all Qibla Arabic strings in `app_ar.arb` (regenerate l10n) | Part 2 (help persistence) & Part 3 (Arabic l10n) | `flutter gen-l10n && flutter analyze` | S |

## Checkpoint
`flutter pub get`, `flutter gen-l10n`, `flutter analyze` (zero warnings), and `flutter test test/core/services/location/` all pass.

## Handed to the integration phase
`LocationService` registration in `core/di/service_locator.dart` (wired in P2 or P1 DI).
