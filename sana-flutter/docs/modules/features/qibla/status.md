# Status: Qibla

> **Updated:** 2026-12-18
> **Branch:** qibla

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | initialize-repo | Spec approved on 2026-12-18 |
| P0 (Foundation & Shared Location) | done | develop | Packages, permissions, LocationService (7/7 tests), l10n, StorageKeys |
| P1 (Qibla Domain, Data & Cubit) | done | develop | Domain, Data, Cubit (17/17 tests) |
| P2 (Qibla UI, Help Dialog & Home Integration) | done | develop | Views, widgets, Home card, DI, Router, integration test (full suite 490/490 passing) |

## Done
- `discovery.md`, `spec.md`, `backlog.md`, `README.md`, and `docs/modules/README.md` created/updated.
- Fix (2026-12-18): resuming from the background keeps the compass running (no loading reset, no location re-request that surfaces the system dialog), shows the location-unavailable screen when location was turned off, and re-shows the custom permission screen when permission is lost; bloc change logs print state transitions only, so sensor updates no longer flood the console.
- Fix (2026-12-18): a denied permission request lands on the denied guidance with the open-settings button and is no longer bounced back to the permission rationale by the resume re-check.

## In progress
-

## Next
- Manual device verification on real Android device (compass rotation, GPS, permissions, haptics, screenshots under `screenshots/qibla/`).
- Independent code review and closing feature docs (`README.md`, `spec.md` developer checkmarks).

## Open questions
- None

## Decisions made this session
- Entry point: simple Qibla card below the Adhkar section in `HomeView`.
- Shared `LocationService` in `core/services/location/` for reuse by PrayerTimes/Adhan later.
- Approved packages: `geolocator`, `sensors_plus`, `permission_handler` + Android location/vibrate permissions (pending pub.dev version verification).

## Resume
- Spec: `docs/modules/features/qibla/spec.md`
- Next skill: `.agents/skills/coding/SKILL.md`
