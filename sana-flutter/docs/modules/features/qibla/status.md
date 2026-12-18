# Status: Qibla

> **Updated:** 2026-12-18
> **Branch:** initialize-repo

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | initialize-repo | Spec approved on 2026-12-18 |
| P0 (Foundation & Shared Location) | done | develop | Packages, permissions, LocationService (7/7 tests), l10n, StorageKeys |
| P1 (Qibla Domain, Data & Cubit) | done | develop | Domain, Data, Cubit (17/17 tests) |

## Done
- `discovery.md`, `spec.md`, `backlog.md`, `README.md`, and `docs/modules/README.md` created/updated.

## In progress
-

## Next
- Approve `plan-p2.md` and implement P2 (Qibla UI, Help Dialog, Home card, DI/Router wiring, widget & integration tests).

## Open questions
- None

## Decisions made this session
- Entry point: simple Qibla card below the Adhkar section in `HomeView`.
- Shared `LocationService` in `core/services/location/` for reuse by PrayerTimes/Adhan later.
- Approved packages: `geolocator`, `sensors_plus`, `permission_handler` + Android location/vibrate permissions (pending pub.dev version verification).

## Resume
- Spec: `docs/modules/features/qibla/spec.md`
- Next skill: `.agents/skills/coding/SKILL.md`
