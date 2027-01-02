# Status: Qibla

> **Updated:** 2027-01-02
> **Branch:** qibla (merged into develop)

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | initialize-repo | Spec approved on 2026-12-18 |
| P0 (Foundation & Shared Location) | done | develop | Packages, permissions, LocationService (7/7 tests), l10n, StorageKeys |
| P1 (Qibla Domain, Data & Cubit) | done | develop | Domain, Data, Cubit (17/17 tests) |
| P2 (Qibla UI, Help Dialog & Home Integration) | done | develop | Views, widgets, Home card, DI, Router, integration test (full suite 490/490 passing) |
| Closing | done | qibla | Independent review PASS; developer device pass approved; screenshot gallery refreshed for the five supplied guidance states (waiting excluded) |

## Done
- `discovery.md`, `spec.md`, `backlog.md`, `README.md`, and `docs/modules/README.md` created/updated.
- Fix (2026-12-18): resuming from the background keeps the compass running (no loading reset, no location re-request that surfaces the system dialog), shows the location-unavailable screen when location was turned off, and re-shows the custom permission screen when permission is lost; bloc change logs print state transitions only, so sensor updates no longer flood the console.
- Fix (2026-12-18): a denied permission request lands on the denied guidance with the open-settings button and is no longer bounced back to the permission rationale by the resume re-check.
- Closing (2026-12-18): resume reattaches both the compass and location streams without recomputing the qibla; core location registrations moved to `service_locator.dart`; missing tests added (compass heading math, watch reconnect, guidance states, a11y tap targets, compact 2.0x screen); help dialog removal recorded in the spec/backlog; feature closed and merged into `develop`.
- Refactor (2026-12-20): dedupe pass over the Qibla feature internals (shared test fake, compass layout, angle utils, stream-error guards, settings/tone helpers).
- Refactor (2026-12-20): removed the empty `LocationModel` in favor of `QiblaLocation`; no behavior change; `flutter analyze` clean and the Qibla test suite passing.
- Fix (2026-12-27): implemented `audit_report.md` items — Lottie `animate: !context.shouldReduceMotion`, location-stream bearing without re-requesting GPS, `isClosed` guard in `emitReading()`, accelerometer/gyroscope error logging, `TimeoutException` logged at `warning`, `if (!mounted)` before second haptic, explicit `QiblaLoading` in `initialize()`, and gyroscope throttling (~30 Hz). All qibla tests (59/59) and the full suite (757/757) pass; integration test passes on `R9AT2059S7L`; `--profile` executed on the device.
- Refactor (2026-12-27): audited feature literals file by file; grouped sensor, geography, and compass-dial values in layer-specific constants, reused shared duration/spacing/number-format tokens, and moved the distance suffix into Arabic localization. All 68 Qibla tests pass, `flutter analyze` is clean, and `git diff --check` passes.
- Screenshots: all 11 guidance states (light/dark) captured under `screenshots/qibla/` and combined in `qibla-preview.png` / `qibla-showcase.png` (waiting and loading refreshed on 2026-12-28).
- Full audit & closure (2027-01-02): reviewed every file line by line (`data`, `domain`, `presentation`, `router`, `tests`, `docs`). Fixed antipodal `sqrt` clamp in `QiblaCalculator`, aligned `25°` tilt boundary in `CompassLocalDataSourceImpl`, moved `QiblaRoutes` into `AppRoutes`, cleaned duplicate `ignore` comments, unused `cardinalLetterSpacing`, mojibake `0°`, and import order; fixed `AppDelayedSkeleton` test timing in `qibla_view_test.dart` and added edge-case unit/repository/data-source tests plus distance assertion in `integration_test/qibla_test.dart`.

## In progress
-

## Next
- None (feature closed as Stable / Production).

## Open questions
- None

## Decisions made this session
- Entry point: simple Qibla card below the Adhkar section in `HomeView`.
- Shared `LocationService` in `core/services/location/` for reuse by PrayerTimes/Adhan later.
- Approved packages: `geolocator`, `sensors_plus`, `permission_handler` + Android location/vibrate permissions (pending pub.dev version verification).

## Resume
- Spec: `docs/modules/features/qibla/spec.md`
- Closed as Stable / Production on 2027-01-02.
