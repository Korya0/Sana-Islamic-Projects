# Status: Qibla

> **Updated:** 2026-12-18
> **Branch:** initialize-repo

## Phases
| Phase | Status | Branch | Notes |
|---|---|---|---|
| Requirements (A/B/C) | done | initialize-repo | Spec approved on 2026-12-18 |

## Done
- `discovery.md`, `spec.md`, `backlog.md`, `README.md`, and `docs/modules/README.md` created/updated.

## In progress
-

## Next
- Start `coding` skill: Stage 1 (Slice into phases / `plan.md`) and Stage 2 (Phase 1 plan), including verifying `geolocator`, `sensors_plus`, and `permission_handler` on pub.dev.

## Open questions
- None

## Decisions made this session
- Entry point: simple Qibla card below the Adhkar section in `HomeView`.
- Shared `LocationService` in `core/services/location/` for reuse by PrayerTimes/Adhan later.
- Approved packages: `geolocator`, `sensors_plus`, `permission_handler` + Android location/vibrate permissions (pending pub.dev version verification).

## Resume
- Spec: `docs/modules/features/qibla/spec.md`
- Next skill: `.agents/skills/coding/SKILL.md`
