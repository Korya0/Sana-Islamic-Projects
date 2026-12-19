# Master plan: Tasbih enhancements

> **Spec:** `spec.md`
> **Created:** 2026-12-19
> **Size:** split into phases (55 requirements across 7 Parts)
> **Split approved by developer:** 2026-12-19
> **Per-phase quality gate (developer-approved 2026-12-19):** every phase ends with `dart format .` + `flutter analyze` + full `flutter test` → developer verifies the phase in the running app → a fresh-context independent `code-review` on the phase diff must pass before the next phase starts. `[x]`, screenshots, and commits stay developer-owned.

## Needs from the developer first
- [ ] Approve this phase split (Gate 2) — no phase plan or code before that.
- [ ] Verify each phase in the running app on a device/emulator after it is built (part of the quality gate).
- [x] New packages: none (reuses `flutter_local_notifications`, `timezone`, `flutter_timezone`, shared `NotificationService`; `AndroidManifest.xml` already has notification/boot/exact-alarm permissions and the boot receiver).
- [x] `SavedTasbeeh` schema change (goal + daily stats + round state): approved 2026-12-19 (`docs/decisions.md`).
- [ ] P3 stops for approval if the phase plan finds any native/`android/` edit is needed.
- [ ] Final screenshots under `screenshots/tasbih/` (developer-owned, requested at closing P4).

## Phases
| ID | Phase | Spec lines covered | Reqs | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|---|
| P0 | Shared numeric foundation, compact display & reading above-target counting | Part 1 (lines 18–30), Part 7 line 103 | 12 | none | none (single agent, sequential) | `plan-p0.md` | done (P1 plan next) |
| P1 | Daily stats, per-item goals & new round (vertical slice) | Part 2 (lines 37–51), Part 6 lines 92–93 | 15 | P0 | none | `plan-p1.md` | implemented (revised after feedback) — awaiting developer verification |
| P2 | Reset confirmation & name-only free salawat presets | Part 3 (lines 57–61), Part 4 (lines 67–69) | 8 | P1 | none | `plan-p2.md` | implemented — awaiting developer verification |
| P3 | Daily reminder notification | Part 5 (lines 75–86) | 12 | P2 (sequential; uses P0 l10n/compact widget) | none | `plan-p3.md` | implemented — awaiting developer verification |
| P4 | Integration & QA close | Part 6 lines 94–95, Part 7 lines 101–102 and 104–107 | 8 | P0–P3 | none | `plan-p4.md` | awaiting device journeys & sign-off |

All phases run sequentially in one branch (`feature/azkar`): they extend the same adhkar feature files, so no phase is parallel-safe. Every phase adds its own unit/widget/integration tests with each task (Part 7 lines 101–102 and 104 are covered per phase and confirmed in P4).

## File ownership
| Phase | Owns (creates and edits) |
|---|---|
| P0 | New shared compact-number widget in `lib/core/widgets/` (+ tests in `test/core/`); cap and counting-limit files: `lib/features/adhkar/domain/constants/adhkar_limits.dart`, cap-related validators/entities/models (`domain/validators/tasbeeh_validators.dart`, `custom_azkar_validators.dart`; `domain/entities/tasbeeh_item.dart`; `data/models/tasbeeh_item_model.dart`, `saved_tasbeeh_model.dart`, `custom_azkar_model.dart`); number-display widgets (`presentation/widgets/common/adhkar_counter_button.dart`, `adhkar_counter_tap.dart`, `adhkar_counter_ring.dart`, `adhkar_counter_bar.dart` increment rule; `presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart`, `tasbeeh_saved_card.dart`, `tasbeeh_home_section.dart`, `tasbeeh_form_sheet.dart`); reading above-target logic (`presentation/cubits/reader/reader_cubit.dart`, `views/adhkar_reader_view.dart`, `views/tasbeeh_view.dart` display-only edit); matching tests incl. the 7 files asserting the old 9999 cap. |
| P1 | `domain/entities/saved_tasbeeh.dart` + `domain/entities/tasbeeh_progress.dart` (global daily stats), `data/constants/tasbeeh_keys.dart` (daily fields), `data/models/saved_tasbeeh_model.dart`, `data/repositories/tasbeeh_repository_impl.dart` (if comments/tests need it), `presentation/cubits/tasbeeh/tasbeeh_cubit.dart` + `tasbeeh_state.dart`, compact `presentation/widgets/tasbeeh/tasbeeh_stats_row.dart`, edits to `views/tasbeeh_view.dart` (per-item goal dialog + options menu), `views/adhkar_reader_view.dart` (completion dialog), `tasbeeh/tasbeeh_home_section.dart`, `tasbeeh/tasbeeh_saved_card.dart`, l10n keys `tasbeehStats*`/completion dialog, matching tests. The global goal card/sheet were removed after feedback. |
| P2 | Shared reset-confirmation dialog under `presentation/widgets/common/` + `adhkar_counter_bar.dart` reset flow, `views/adhkar_reader_view.dart`, `views/tasbeeh_view.dart`, `presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart`, `tasbeeh_home_section.dart`, `presentation/cubits/tasbeeh/tasbeeh_cubit.dart` (`addPreset`), `domain/constants/adhkar_limits.dart` (preset target constant), l10n keys `resetConfirm*`/`tasbihPreset*`, matching tests. |
| P3 | `lib/core/services/notifications/notification_service.dart` + `local_notification_service.dart` (+ tests), new reminder domain/data/cubit under `lib/features/adhkar/` (tasbih reminder settings, schedules, follow-up), `data/constants/tasbeeh_keys.dart` (reminder settings key), reusable permission-sheet pieces extracted from `presentation/widgets/reminder/reminder_sheet.dart` + `presentation/cubits/reminder/reminder_cubit.dart`, `presentation/widgets/settings/adhkar_settings_sheet.dart` (تذكير يومي section), `views/tasbeeh_view.dart` (auto-enable on open), `lib/core/router/features/adhkar_router.dart` (tap payload → tasbih screen), `lib/core/di/features/adhkar_di.dart`, lifecycle resume hook for follow-up cancellation, l10n keys `tasbihReminder*`, matching tests. |
| P4 | `integration_test/` cross-phase journeys; final l10n/RTL/text-scale/reduce-motion sweep fixes limited to wiring; `docs/modules/features/tasbih/README.md`, `status.md`, `docs/modules/README.md`, `docs/decisions.md` if anything new appears. |

## Shared files (handled per rules below)
- `pubspec.yaml`: not touched (no new packages).
- `lib/core/l10n/app_ar.arb` + gen-l10n output: each phase adds only its own key-prefix block (listed above) and regenerates with the Flutter tool; generated files are never hand-edited.
- `lib/core/di/features/adhkar_di.dart`, `lib/core/router/features/adhkar_router.dart`, `lib/core/services/notifications/**`: edited only by P3 (sequential run), re-verified in P4; must keep adhkar reminder behavior intact.
- `android/`: no edit expected (manifest already configured for reminders); any needed change stops for developer approval.

## Integration phase
P4 wires nothing new unless a gap is found: it runs the full suite plus new integration tests for the cross-phase flows (counting past 9999 → goal → dialog → close/new round → reset confirm/presets → reminder enable/disable/tap), verifies Part 6 shared behavior, requests developer screenshots and final review sign-off, and updates the feature docs.

## Risks and unknowns
- **`NotificationService` gap:** today it only exposes weekly recurring schedules with block-of-8 ids and `cancel`; P3 needs a daily recurring reminder, a same-day one-shot follow-up, tasbih payload routing (open/background/closed) and follow-up cancellation on app resume. Mitigation: first P3 task is a short spike on plugin `23.2.0` scheduling (daily `matchDateTimeComponents`, one-shot `zonedSchedule`, boot reschedule via the existing receiver) and extending the service without disturbing adhkar reminder slots; re-run reminder tests.
- **App-resume hook:** "opening the app cancels today's follow-up" needs a lifecycle observer; spike in P3 to reuse the existing `onResume` pattern.
- **Round progress vs item target cycle:** resolved after developer feedback in the P1 revision: there is no global round or daily goal; each item target is its own goal with its own congratulation, item counters reset daily, and today/best/streak are global stats.
- **Gauge wrap / big numbers:** free-mode display must show the real compact count while ring/dot wrap may stay at 1000; keep existing ring tests passing and update only old-cap expectations.
- **Day rollover while open/background and clock changes:** inject a clock/date provider for deterministic tests in P1.
- **Text scale 2.0, RTL, dark mode:** new goal card, stats row, dialog and reminder rows need widget tests per phase, plus the P4 sweep.
