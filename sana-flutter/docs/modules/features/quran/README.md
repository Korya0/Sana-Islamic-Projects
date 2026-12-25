# Quran

> **Last reviewed:** 2026-12-25
> **Status:** In development

## Purpose & Scope
- **Goal:** Let users open the full Quran reading experience from the top of the Home screen with shortcuts, customized reader controls (index, fonts, auto-scroll, single-ayah audio, ayah menu), tasmee with microphone permission, and clean return to Home.
- **Out of scope:** Last-read display outside the Quran library, custom ayah-repeat control, expanding tasmee beyond the library flow, Khatmat tracking, and APK/AAB size delta measurement.

## Local Library Maintenance
See [`local_library_maintenance.md`](local_library_maintenance.md) (to be created in P0).

## Spec & Plan
- [`discovery.md`](discovery.md)
- [`spec.md`](spec.md)
- [`plan.md`](plan.md)
- [`status.md`](status.md)

## Decisions
### D-001: No app-owned loading UI for the Quran reader
- **Decision:** While `QuranLibrary.init` runs, the Quran route renders an empty scaffold; the library's own indicator is the only one.
- **Reason:** Avoid duplicating loading indicators (carried over from `muslim_app` UX).
- **Date:** 2026-12-25
- **Status:** Active
