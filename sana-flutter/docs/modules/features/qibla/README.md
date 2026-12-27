# Qibla

> **Last reviewed:** 2026-12-27
> **Status:** Stable

## Purpose & Scope
- **Goal:** find the Qibla direction accurately from the user's coordinates with the device compass, live Arabic guidance, the local distance to the Kaaba, and an offline-first flow (bearing is computed locally, no network call).
- **Out of scope:** the interactive help dialog (removed by the developer) and a manual city picker or cached last-known location fallback (deferred in `docs/backlog.md`).

## Sources of Truth
- `lib/features/qibla/presentation/cubits/qibla/qibla_cubit.dart` (state machine, lifecycle resume, permission/location re-checks)
- `lib/features/qibla/data/data_sources/compass_local_data_source_impl.dart` (tilt-compensated heading, smoothing, accuracy)
- `lib/features/qibla/domain/utils/qibla_calculator.dart` (spherical bearing)
- `lib/features/qibla/domain/constants/qibla_geography_constants.dart` (Kaaba coordinates and Earth radius)
- `lib/core/services/location/location_service.dart` (shared permission + location contract)
- `lib/core/router/features/qibla_router.dart` (route and home-section wiring)

## Glossary
| Term | Meaning |
|---|---|
| Qibla | The direction from the user's coordinates to the Kaaba, in degrees clockwise from true north. |
| Heading | The phone's top direction from the magnetometer, fused with gyroscope rotation when flat and accelerometer data for tilt compensation. |
| Tilt | The angle between the phone and the flat plane; above `25Â°` the user is asked to lay it flat. |
| Low accuracy | The magnetic field strength is outside the usable range (interference), so guidance warns instead of trusting the heading. |
| Facing | Flat, accurate, and within the `Â±3Â°` tolerance of the Qibla direction. |

## Architecture & Flow
```mermaid
flowchart TD
  Home[Home route] --> View[QiblaView]
  View --> Cubit[QiblaCubit]
  Cubit --> Repo[QiblaRepository]
  Repo --> Compass[CompassLocalDataSource / sensors_plus]
  Repo --> Location[LocationLocalDataSource]
  Location --> Service[LocationService]
  Service --> Geo[geolocator + permission_handler]
  Cubit -. observes .-> Lifecycle[WidgetsBinding lifecycle]
```
`QiblaView` renders one screen per state; the cubit owns permission, tracking, and resume behavior. The home never imports the feature: the app router composes the home section and wires the tap.

## State & UI
- States: `QiblaInitial`/`QiblaLoading` (skeleton), `QiblaPermission` (rationale + "Allow location"), `QiblaDenied` (steps + "Open settings"), `QiblaFailed` (location unavailable + "Open location settings"), `QiblaUnsupported`, and `QiblaCompass` (guidance card + dial).
- The guidance card prioritizes: facing, low accuracy, not flat, waiting for a heading, then turn right/left with the remaining degrees.
- The active compass shows the user's distance to the Kaaba while a heading is available; distance is localized and calculated locally.
- Backgrounding schedules sensor/location stream cancellation after 3 seconds. A quick notification-shade pull/return cancels the timer and keeps active subscriptions attached (no freeze). If the app stays backgrounded, subscriptions are cancelled with a timeout-bounded cancel. On resume the cubit re-checks permission and the location service: a lost permission re-shows the custom permission screen, a turned-off location shows the location-unavailable screen, and otherwise streams are reattached only when needed (no loading reset, no new location request).

## Data & Storage
None: the feature keeps everything in memory (no Hive keys, no cached location by design).

## Edge Cases & Limitations
- **Denied twice:** Android stops showing its dialog; the app lands on the denied guidance with the open-settings button and never bounces back to the rationale screen.
- **Location turned off while backgrounded:** resume shows the location-unavailable state instead of a stale, working-looking compass.
- **No magnetometer:** the unsupported state offers a back action (web debug included).
- **System location dialog:** the one-shot position request on first tracking can surface Android's location-accuracy dialog; resume never re-requests position, so it does not reappear from backgrounding.

## Decisions
### D-001: Custom permission and denied screens instead of relying on system prompts
- **Decision:** the app shows its own rationale/denied/location-unavailable states and only triggers the system prompt from the "Allow" action.
- **Reason:** Android stops prompting after two denials, which would leave the user stuck.
- **Rejected alternatives:** re-requesting blindly and showing the system dialog.
- **Date:** 2026-12-18
- **Status:** Active

### D-002: Resume reattaches streams without recomputing the Qibla
- **Decision:** on resume, keep the known Qibla entity and reattach the compass and location streams; only re-run full tracking when the screen was not showing the compass.
- **Reason:** a fresh one-shot location request resets the UI to loading and can surface the system dialog.
- **Rejected alternatives:** calling the full `startTracking` on every resume.
- **Date:** 2026-12-18
- **Status:** Active

## Tech Debt / Incomplete
- `--profile --no-dds` re-measurement on `SM A226B / R9AT2059S7L` (Android 13 / API 33, synthetic 60 Hz stream) is recorded in `audit_report.md` (`7.35ms` avg build, `19.34ms` worst build, `1` vsync miss). Note that the `33ms` gyroscope throttle lives in `CompassLocalDataSourceImpl` and is only exercised on real hardware sensor streams.

## Screenshots
The facing, turn-right, turn-left, not-flat, and low-accuracy guidance states were refreshed from supplied `SM A226B` (Android 13 / API 33) captures in light and dark mode. Other states retain their existing captures; waiting was not part of this refresh. Individual PNGs are kept in `screenshots/qibla/`, and the Home entry card is excluded until its design is finalized:

![Qibla feature states, light and dark](../../../../screenshots/qibla/qibla-showcase.png)

