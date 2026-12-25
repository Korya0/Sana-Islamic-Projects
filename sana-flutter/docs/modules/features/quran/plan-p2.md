# Plan P2: Reader View, Home Section & Help Dialog

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 (6 reqs), Part 2 (9 reqs), Part 3 (6 reqs), Part 4 (UI/sheet/tasmee/disposal reqs).
> **Approved by developer:** 2026-12-25

## Needs first
- [x] P0 & P1 complete and verified.
- [x] Developer approval of this P2 task list (Gate 2).

## Owns
- `lib/core/widgets/app_action_toolbar.dart` (shared bordered toolbar + divider, adapted to `sana-flutter` tokens)
- `lib/core/widgets/controls/app_icon_label_button.dart` (shared centered icon + marquee label button, adapted to `sana-flutter` tokens)
- `lib/features/quran/presentation/views/quran_view.dart`
- `lib/features/quran/presentation/widgets/quran_reading_section.dart`
- `lib/features/quran/presentation/widgets/quran_help/**`
- `test/features/quran/presentation/views/**`
- `test/features/quran/presentation/widgets/**`

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Add minimal shared toolbar widgets (`AppActionToolbar`, `AppActionToolbarDivider`, `AppIconLabelButton`) in `lib/core/widgets/` matching `sana-flutter` tokens (`AppSpacing`, `AppRadius`, `AppTextStyles`, `AppPressable`, `AppMarqueeText`) | Parts 1 & 2 (fixed bordered toolbar, dividers, centered icon + single-line marquee label) | `dart format`; `flutter analyze` | S |
| 2 | Port `quran_help/` (3-page `QuranHelpDialog` with ayah long-press, tasmee, auto-scroll illustrations) adapted to `sana-flutter` theme tokens, `AppDialog`, `AppTextStyles`, and `context.l10n` | Part 1 ("Tapping «إرشادات» opens a three-page help dialog...") | `flutter test test/features/quran/presentation/widgets/quran_help_dialog_test.dart` | M |
| 3 | Port `QuranReadingSection` (4 actions: «ابدأ القراءة», «الفهرس», «الفواصل», «إرشادات») using `AppSectionHeader` + `AppActionToolbar` + `AppIconLabelButton` + `QuranLibraryIcon` + widget test | Part 1 (all 6 reqs) | `flutter test test/features/quran/presentation/widgets/quran_reading_section_test.dart` | S |
| 4 | Port `QuranView` (no loading skeleton `D-001`, inline error + retry, custom top bar with `quran_back_arrow.svg`, `QuranMenuController`, fonts dialog, index/bookmark/ayah menu/single-ayah audio styling, auto-scroll, `_MicrophonePermissionSheet` using `AppBottomSheet`/`AppSheetHeader`/`AppStateContent`, clean disposal; `get` used strictly here) + widget tests (loading, error/retry, ready/toolbar, permission sheet) | Parts 2, 3, and 4 UI & disposal reqs | `flutter test test/features/quran/presentation/views/quran_view_test.dart` | M |

## Checkpoint
After P2: all Quran widget tests pass in Light and Dark themes; `dart format` and `flutter analyze` are zero warnings.

## Handed to the integration phase
`P3` registers DI (`MicrophonePlatform`, `MicrophonePermissionService`, `InitializeQuranUseCase`, `QuranCubit`), adds `GoRoute(path: AppRoutes.quran, ...)` in `app_router.dart`, mounts `QuranReadingSection` first at the top of `HomeView`, runs the full suite, and updates `README.md` / `status.md`.
