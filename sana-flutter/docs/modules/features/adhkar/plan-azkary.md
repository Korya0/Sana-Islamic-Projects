# Master plan: Adhkar — Azkary content and home navigation

> **Spec:** `spec-azkary.md`
> **Created:** 2026-12-30
> **Size:** split into phases
> **Split approved by developer:** 2026-12-30 (Gate 2, Stage 1 — "موافق على كل دا ابدا")

Feature folder: `lib/features/adhkar/`. Source content: `C:/Sana-Islamic-Projects/azkary/assets/content/` (commit `e6e82ccf7eb40fb67eb9118b11b413f22cbda0ae`; `tib.json` already deleted). No backend, no new packages, no native changes.

## Needs from the developer first

- [x] Approve deleting the old asset files `assets/json/azkar/{categories,morning,evening,after_prayer,sleep,waking_up}.json` and replacing them with the converted Azkary files (ask-first: delete files, data schema change) — approved 2026-12-30.
- [x] Approve the data/domain schema change: item ids become strings (`hisn-001`), categories gain a group, and new collection and Quranic-duas content is added (ask-first: public API/schema change). Persisted custom-azkar, reminder, and pin keys stay string category keys — approved 2026-12-30.
- [x] Confirm the four Open Questions in `spec-azkary.md` (or accept the assumptions) — all four assumptions confirmed 2026-12-30.
- [ ] Nothing else: no new dependency, permission, or native config.

## Phases

| ID | Phase | Spec parts covered | Depends on | Plan file | Status |
|---|---|---|---|---|---|
| A1 | Content conversion and data foundation: convert Azkary JSON to app assets, delete old assets, update entities/models/repositories/data source/DI for string ids, groups, collections, and Quranic duas; adapt reader, editor, custom azkar, and reminder code to compile; unit tests | Out of Scope cleaning rules, Parts 4, 5 | — | `plan-azkary-a1.md` | done |
| A2 | Home and sheets UI: quick shortcuts with defaults and add cell, five section cards, حصن المسلم group-toggle sheet, collection sheet, Quranic-duas sheet, router wiring, l10n, icons, pin actions for new items; loading/error states; widget tests | Parts 1, 2, 3 | A1 | `plan-azkary-a2.md` | done |
| A3 | Integration and verification: custom categories on home, reminders/prune, edit/restore, Quran presentation details, integration tests, full analyze/test, docs | Parts 3, 4, 5, 6 | A1, A2 | `plan-azkary-a3.md` | done |

## File ownership

| Phase | Owns (creates and edits) |
|---|---|
| A1 | `assets/json/azkar/**`, `lib/features/adhkar/data/**`, `lib/features/adhkar/domain/**`, `lib/core/constants/app_assets.dart`, `test/features/adhkar/data/**`, `test/features/adhkar/domain/**`, and the minimal compile fixes in `lib/features/adhkar/presentation/**` and `lib/core/router/features/adhkar_router.dart` caused by the id/schema change |
| A2 | `lib/features/adhkar/presentation/widgets/adhkar_home_section/**`, new sheet widgets under `lib/features/adhkar/presentation/widgets/**`, `lib/features/adhkar/presentation/cubits/categories/**`, home-related `lib/features/adhkar/presentation/views/**`, `lib/core/router/features/adhkar_router.dart`, `lib/core/l10n/app_ar.arb`, `lib/features/adhkar/presentation/utils/**`, and their tests |
| A3 | Reader/Quran presentation widgets, reminder/custom-azkar integration slices, integration tests, feature docs, screenshots request |

## Shared files (touched only where listed)

`lib/core/di/service_locator.dart` and `lib/core/l10n/*.arb` are edited only by A1 (DI for new repositories) and A2 (new labels). No `pubspec.yaml` change, no new package.

## Verification per phase

Each phase ends with `dart format`, `flutter analyze` (zero warnings), focused tests passing, and a `status.md` update. Full `flutter test` and device verification happen in A3.
