# Status: Names of Allah

- **Stage:** Stage 2 — Plan & Implement (`coding` -> P0 done, P1 planned)
- **Done:**
  - Branch `feature/names-of-allah` created; `discovery.md`, `spec.md`, `plan.md`, `plan-p0.md`
  - P0 complete: cleaned JSON (`assets/json/names_of_allah/asma_allah_alhusna.json`), unified `AppTopBar` & `AppSliverAppBar` (`lib/core/widgets/app_header.dart`), migrated Qibla & Adhkar headers, removed Adhkar copy toast, data layer + unit tests, DI + routes + l10n
  - Verified: `dart format .`, `flutter analyze` (0 issues), 21/21 targeted tests pass
- **In progress:**
  - `plan-p1.md` awaiting Gate 2 approval
- **Next:**
  - Approve `plan-p1.md` -> implement P1 (Home entry card + `NamesOfAllahCubit` + `NamesOfAllahView` grid & Arabic-only search + tests)
- **Resume command:** Read `docs/modules/features/names-of-allah/plan-p1.md` and `status.md`
