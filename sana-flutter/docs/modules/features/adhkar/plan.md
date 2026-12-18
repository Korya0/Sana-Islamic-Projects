# Master plan: Adhkar

> **Spec:** `spec.md`
> **Created:** 2026-12-16
> **Size:** split into phases
> **Split approved by developer:** 2026-12-16 (Gate 2, Stage 1)

Feature folder: `lib/features/adhkar/` (feature-first clean architecture, copying the home feature's shape). Bundled data already lives in `assets/json/azkar/` (7 types, 96 items) and `assets/audio/azkar/` (32 MP3s); no backend anywhere in this plan.

## Needs from the developer first

- [x] P1: add audio package `just_audio ^0.10.6` — approved by developer 2026-12-16 at the measured size (+1.591 MB on the AAB file, ~+0.56 MB delivered per device; native MediaPlayer alternative declined) (spike: play asset MP3, auto-continue, stop on navigation/exit).
- [x] P1: owned Android volume-button bridge (old app D-023 pattern: `MainActivity` key interception + MethodChannel keeping the enable/disable lifetime in Dart) — approved by developer 2026-12-16.
- [ ] P4: approve a local-notification/scheduling package and the shared notification approach (no shared service exists in sana yet; needs its own minimal spec + native config + permissions) — ask-first, decided at P4 start, not in this split.
- [ ] P2 onward: nothing new unless a package/native need appears mid-phase (stop and ask).

## Phases

| ID | Phase | Spec lines covered | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|
| P1 | Reading + shared settings + audio: bundled categories/reader, session counter, copy, font-size/haptics/volume settings, per-item audio playback | Parts 1, 5 (settings/volume/haptics), 6, 7 | — | — | `plan-p1.md` | in progress — tasks 1-9 done, reader view next |
| P2 | Tasbeeh: home card, counter screen, presets/items, persisted counts | Part 2 | P1 (reading card, counter pill, settings) | — | `plan-p2.md` | not planned |
| P3 | Custom azkar: custom categories, built-in overrides/restore, full-screen zikr form, reorder | Part 3 | P1 (categories resolution, reader) | — | `plan-p3.md` | not planned |
| P4 | Reminders: any category eligible (max 5, morning/evening two schedules), form, permissions states, schedule consistency | Part 4 | P1, P3 (custom categories; delete/restore interactions) | — | `plan-p4.md` | not planned |
| P5 | Favorites pinning (small home addition) | Part 1 line 27 (line 28 time badge cancelled by the developer 2026-12-18) | P1 (home grid) | P2/P3 only if file ownership stays disjoint (it does not — home view is shared, so sequential) | `plan-p5.md` | in progress — code complete, awaiting device check |
| P6 | Help dialog (postponed entirely to the last phase by developer decision) | Part 1 settings entry (help entry point) | P1, P2, P3 (all surfaces it explains exist) | — | `plan-p6.md` | not planned |

## File ownership

| Phase | Owns (creates and edits) |
|---|---|
| P1 | `lib/features/adhkar/data/**` (models, bundled JSON data source, settings storage), `lib/features/adhkar/domain/**`, `lib/features/adhkar/presentation/**` (categories/reader/settings cubits and views), audio service inside the feature, `test/features/adhkar/**` for the same |
| P2 | tasbeeh slices under the same feature folders (`data` tasbeeh store, `domain` tasbeeh, `presentation` tasbeeh cubits/views), its tests |
| P3 | custom-category slices (storage, overrides/restore resolution, management + form views), its tests |
| P4 | reminder slices (storage, scheduling gateway inside the feature pending the shared-service decision, form sheet), its tests |
| P5 | favorites storage + home grid additions, its tests |
| P6 | help dialog widgets/content inside the feature, its tests |

## Shared files (edited only by Foundation or Integration)

`pubspec.yaml`, `lib/core/di/service_locator.dart`, `lib/core/router/app_router.dart`, route constants, `lib/core/l10n/*.arb`, `lib/core/constants/app_assets.dart`, `lib/core/services/storage/storage_keys.dart`, shared tokens/widgets in `lib/core/**`.

## Integration phase

Wires phases together, edits shared files, runs the full suite and cross-phase checks.

- Wire DI registrations, routes, and l10n keys for all phases; confirm the home screen composition (tasbeeh card above the categories grid, options in the section header).
- Full format/analyze/test run; request developer screenshots for every view/state into `screenshots/adhkar/`; feature README update is the pre-merge closing stage (spec Part 8).

## Risks and unknowns

- Audio package behavior on Android asset playback + auto-continue -> spike as P1's first task (verify on pub.dev, tiny play/stop/navigation prototype, developer listens).
- Volume-button interception is Android-native only -> spike the owned bridge in P1 before building settings UI on it; degrade gracefully off Android.
- Notification scheduling limits (exact alarms, battery optimization, OEM variance) are unverified for the chosen package -> P4 starts with a research/spike task and the package decision; spec Part 4 stays behavioral until then.
- Reader completion/auto-close and progress-clamping on edit are the subtlest behaviors (old spec Parts 1/5) -> cubit tests written with the reader task, not after.
- Bundled texts are not production-approved until محمود محمد verifies them and the Part 7 diff check passes (spec Part 8) -> no release claim before that gate, regardless of phase order.
