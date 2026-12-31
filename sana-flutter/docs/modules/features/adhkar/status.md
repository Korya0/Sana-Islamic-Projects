# Status: Adhkar

> **Updated:** 2026-12-29
> **Branch:** adhkar

## Phases
| Phase | Status (not planned / planned / in progress / blocked / verifying / done) | Branch | Notes |
|---|---|---|---|
| Requirements (Light) | in progress | feature/azkar | discovery.md drafted; Gate 1 confirmation pending |
| Spec (Gate 1) | not planned | feature/azkar | spec.md drafted only after scope confirmation |
| Plan & implement (Gate 2) | not planned | feature/azkar | One spec, phased: P1 reading+settings, P2 tasbeeh, P3 custom, P4 reminders, help last (proposed) |
| Verify & test (Gate 3) | not planned | feature/azkar | |
| Review (Gate 4) | not planned | feature/azkar | Fresh-context agent |
| Performance (Gate 5, if needed) | not planned | feature/azkar | |
| Close docs (Gate 6) | done | feature/azkar | Closed 2026-12-18; Part 8 box 172 (screenshots) deferred by the developer |

## Done
- Added a two-tab bottom navigation for Home and Adhkar; moved the tasbeeh
  and adhkar sections into the Adhkar tab. Focused navigation/section tests
  pass (26) and `flutter analyze` is clean.
- Added a non-full-width create button below initial tasbeeh presets on home and
  the tasbeeh screen; all-zero stats are hidden. Focused UI tests pass and
  `flutter analyze` is clean.
- Stacked the tasbeeh stats values below their labels, spaced the cells evenly,
  and increased their typography; the focused widget tests pass (3) and
  `flutter analyze` is clean. Developer screenshots remain pending.
- Updated saved-tasbeeh list actions to open edit/delete from a vertical three-dot menu;
  editor-item actions now follow the same menu pattern when removal is available;
  counter-card actions now open from a menu while count and decrement stay visible.
  Focused widget tests pass (80); `flutter analyze` is clean. Integration test and
  developer screenshots remain pending; no Android device/emulator is connected.
- Branch `feature/azkar` created from `develop` (2026-12-16).
- Old-project intake verified: `D:\flutter_workspace\flutter_Projects\muslim_app` — azkar feature
  (143 Dart files, 110 test files, 70 screenshots, 7 doc files, 24 JSON data files).
- Sana intake read: `project.md`, `docs/decisions.md`, `docs/backlog.md`, `docs/modules/README.md`,
  orchestrator + requirements skills (Light mode A2–A5, B draft).
- Scope decision by developer: one big spec, all four components, phased execution.
- Drafted `docs/modules/features/adhkar/discovery.md` (constraint map, candidates C-01…C-12,
  conflicts, platform differences, gap check G-01…G-06, questions with defaults).
- Developer confirmed C-12 (tashkeel-stripping pass) as requirement **In** (2026-12-16),
  definition as proposed; C-11 (line-break pass) still proposed pending explicit confirmation.
- Developer confirmed conflict options (a) ×4, G-01 slug, G-04 assumption, G-06 note, and the
  named-verifier requirement (G-03, name pending) on 2026-12-16. Still open: G-02 (Out list,
  explained), G-05 (phase order), C-11 confirmation.
- Inventoried new source `C:\Users\mahmo\Downloads\Adhkar-json-main` (132 categories, 267 items,
  184 MB audio) and wrote `source-audio-report.md` (release-size scenarios, hosting options,
  security/rights).
- Developer selection v2 recorded (2026-12-16): per-item audio only (category tracks excluded);
  audio only for cats 1 (morning & evening combined) + 27 (17.94 MB @ source 128 kbps stereo);
  text-only: 2, 3, mosque (10+11+12), clothes (14–17), prayer supplications (18–26, confirmed
  name); deleted: adhan (13), ablution (6+7), home (8+9), all unselected. 7 types / 96 items.
  Selected audio denoised+compressed 2026-12-16 (ffmpeg anlmdn → 32 kbps mono MP3): 17.94 MB → 3.35 MB (−81%).
  Embedded-vs-hosted resolved: embedded, no Supabase/hosting for audio.
- Cleaned `other/Adhkar-json-main` (2026-12-16): adhkar.json filtered to 20 cats / 96 items;
  366 audio files deleted (166.08 MB), 32 kept (17.94 MB).
- Transformed the `other/` copy (2026-12-16): merged into 7 types / 96 items, renamed
  categories and audio files (`morning-evening_01..24`, `after-prayer_01..08`), cleaned texts
  (editorial wrappers removed, trailing annotations to `description`, C-11 line breaks, C-12
  tashkeel stripping outside Quranic spans). Verifier approval pending before production.
- Restructured `other/Adhkar-json-main` (2026-12-16) to the sana assets layout: per-type JSON
  files + `categories.json` (after-prayer #2, renamed أذكار بعد الصلاة / أذكار الاستيقاظ),
  global item ids 1..96; single `adhkar.json` removed (backup in temp).
- Copied selected data into app assets (2026-12-16): 8 JSON files into `assets/json/azkar/`
  replacing the previous 24 (git-tracked, recoverable), 32 MP3s into `assets/audio/azkar/`
  (existing salawat files kept in `assets/audio/` root; JSON audio refs updated to
  `audio/azkar/...`). Morning/evening reminder decided: two separate schedules
  (spec Part 4 updated; budget counting assumption recorded in Open Questions).
- Deleted the whole `other/` staging folder (2026-12-16) after the move; originals/backups
  remain in temp outside the repo. Spec Part 1 approved by developer (Gate 1 partial);
  remaining Parts presented one by one for approval.
- Wrote `spec.md` draft (2026-12-16): 82 requirements in 8 Parts (reading, tasbeeh, custom,
  reminders, shared, audio playback, bundled-text presentation, QA) converted from the old
  spec plus all developer decisions (C-11/C-12, C-13 selection, conflicts (a)×4, embedded
  denoised 32k audio). Gate 1 approval pending; open items are listed in the spec's
  Open Questions (Goal/Out confirmation, verifier name, combined morning/evening reminder
  meaning, shared notification service/package, C-07..C-10 verdicts).
- Listening trials regenerated in `other/Adhkar-json-main/audio-trials/` (2026-12-16, old
  trials deleted): from the original only — original 128k reference, anlmdn strong1/strong2
  and afftdn-strong at 32k. Measured pause RMS: original −51.4 dB, strong anlmdn −66.1 dB,
  afftdn-strong −50.0 dB (no gain), loudness preserved. Folder audio stays at mild denoised
  32k (3.35 MB) until the developer picks a level by ear.
- Developer heard no difference between denoise levels; added Opus 32k + AAC 48k trials
  (from original, mild denoise) to `audio-trials/` — perceived noise is mostly MP3-32k
  artifacts. Developer listened and chose the smallest overall: denoised MP3 32k already
  applied to all 32 files (3.35 MB, verified) — no folder change; embed-vs-host still open. WAV
  listening copies of the Opus/AAC trials were added to `audio-trials/` (his player cannot
  open .opus/.m4a directly; WAV holds the identical decoded audio for comparison only).
- Zip-layer measured on the final 32 MP3s: 3.35 MB → 3.29 MB (~2%); recommendation is to embed
  MP3s as-is (adds ~3.4 MB to first download). Embed confirmed by developer 2026-12-16 (no Supabase/hosting for audio); `audio-trials/` deleted the same day.
- Spec Parts 1–8 approved by developer (Gate 1 partial, 2026-12-16); Part 8 (screenshots in
  `screenshots/adhkar/` + feature README/docs review) is the agreed pre-merge closing stage;
  Part 7 amended:
  istia'dha and basmala each on their own line when both precede a verse, and the
  presentation rules live in the bundled JSON data, not in code; Part 6 amended: audio
  auto-continues to the next item on completion, manual card navigation stops playback;
  Part 4 amended: any
  category (custom or built-in) is reminder-eligible up to five categories, and
  battery-optimization guidance appears in the same notification-permission state. Assets committed as
  `0228f86` on `feature/azkar` (not pushed; docs folder intentionally not in that commit).
  Remaining Parts presented one by one.

- Gate 1 passed in full (2026-12-16): Goal and Out of Scope confirmed (Out items plus
  C-09/C-10 Later appended to `docs/backlog.md`), phase order confirmed with the help dialog
  postponed entirely to the final stage, C-07/C-08 confirmed In (now Part 1 requirements),
  verifier: محمود محمد. Next gate: Gate 2 (plan approval) before any feature code.
- Wrote master `plan.md` (2026-12-16): split P1 reading+settings+audio, P2 tasbeeh,
  P3 custom, P4 reminders, P5 favorites/badge, P6 help dialog (postponed last), plus an
  integration phase. Split approved by developer (Gate 2 Stage 1); per-phase plans follow
  one by one, each run through coding (plan → implement → verify) and testing, with a
  fresh-context code-review per phase; documentation closing and build-and-release stay
  at the end (orchestrator pipeline).
- Wrote `⁦plan-p1.md⁩` (2026-12-16): 13 tasks bottom-up (audio + volume spikes first, then
  domain/data/settings, audio + volume services, reader cubit, home/reader/settings views,
  wiring, integration test), checkpoints C1 spikes-on-device / C2 runnable reading / C3 review-ready.
  Verified against the live codebase and pub.dev (`⁦just_audio 0.10.6⁩`; old-app volume bridge
  pattern `⁦sana/volume_buttons⁩` located in `⁦muslim_app⁩`). Gate 2 approval of plan-p1 pending;
  no feature code yet.
- Developer approved the volume-bridge native edit and the three plan-p1 assumptions
  (2026-12-16); `just_audio` held pending its size. Size probe (throwaway app in temp,
  repo `pubspec.yaml` untouched, probe deleted): release AAB 42.207 -> 43.798 MB
  (+1.591 MB on disk; ~0.98 MB is unshipped proguard-map/symbol metadata, ~+0.56 MB
  reaches a device: classes.dex +0.53 MB compressed, libdartjni.so ~26 KB/one ABI,
  Dart ~4 KB). Probe builds hit the Kotlin incremental-cache compile failure in
  `:audio_session` twice; `kotlin.incremental=false` (probe only) fixed it — sana will
  likely need the same `android/gradle.properties` line (build config, ask-first) or a
  file-lock fix when the package lands.
- Plan-p1 approved and spikes implemented (2026-12-16): `just_audio` added to
  `pubspec.yaml`; audio + volume contracts (domain) with `just_audio` and
  MethodChannel implementations (data); Android volume bridge in `MainActivity.kt`
  (channel `sana/volume_buttons`); temporary spike view + route + temporary home entry
  (checkpoint C1, removed at integration); `adhkar_*` l10n keys generated. The sana
  build reproduced the Kotlin incremental-cache failure in `:audio_session`, so
  `kotlin.incremental=false` was added to `android/gradle.properties`; the debug APK
  then builds. `flutter analyze` clean; full `flutter test` 76/76. Spec status is now
  In progress. Next: developer C1 device check (playback auto-continue + volume
  counting), then plan-p1 tasks 3-5. Nothing committed yet.
- C1 passed on the developer's device (2026-12-16): bundled playback auto-continued to
  the next item and volume buttons counted without changing system volume. Cleanup per
  developer feedback: `pubspec.yaml` audio comment shortened to `# Audio`; volume
  channel/method/payload strings collected into `VolumeButtonsKeys` (mirrored in
  `MainActivity.kt`) and used by the service + its test; all spike-only artifacts
  deleted (spike view, spike route, temporary home entry in `home_view.dart`, spike
  l10n keys, spike view test) — the two services, the Android bridge, and their DI
  registrations stay. After cleanup: analyze clean, `flutter test` 72/72, no
  `adhkarSpike` references left in `lib/` or `test/`. Next: plan-p1 tasks 3-5.
- Developer clarified the cleanup missed the pre-existing TEMP showcase in
  `home_view.dart`; removed it all (2026-12-16): the placeholder home is now
  title-only (222 -> 29 lines) until the real home composition lands at
  integration. The showcased core widgets are untouched and keep their own tests.
  `home_view_test` updated (settle back on — no forever animations left);
  analyze clean, `flutter test` 72/72.
- Plan-p1 tasks 3–5 implemented (2026-12-16): `Result`/`Success`/`FailureResult`
  added to `core/error`; domain entities (`AzkarCategory`, `AzkarItem`,
  `ReadingSettings` with step range 0–4) and repository contracts; manual JSON
  models (audio paths normalized to `assets/...`), `BundledAzkarDataSource` over an
  injected `AssetBundle`, `AdhkarRepositoryImpl` returning `Result`, in-memory fakes;
  settings storage as one JSON blob under `adhkar_reading_settings` (defaults on
  first read, explicit volume opt-out kept, clamped steps, corrupt payload falls
  back without being destroyed); DI registrations for datasource + both
  repositories. Analyze clean; `flutter test` 100/100 (28 new tests). Next: task 8
  reader cubit (task 6 audio service and task 7 volume bridge already exist from
  the spikes; registration hooks land with the reader).
- Committed the pre-tasks-3–5 work separately as `523fc4f` (spikes + cleanups,
  18 files) at the developer's request; verified standalone in a temporary
  worktree (analyze clean, 72/72). Tasks 3–5 above remain uncommitted in the
  working tree for their own commit.
- Committed tasks 3–5 as `ddefadd` (32 files) and verified it standalone in a
  temp worktree (analyze clean, 100/100). Task 8 implemented (2026-12-16):
  `ReaderCubit` + sealed states — session-only counters capped at
  `AppSpacing.adhkarCountCap`, jump to first incomplete on completion,
  completion signaled once, exit-confirmation getter, manual navigation stops
  audio, volume up counts first incomplete / down decrements current (both
  gated by settings), injectable haptics (light/medium/heavy), settings updates
  persisted through the cubit. 16 new tests; analyze clean, 116/116 overall.
  Next: task 9 categories home cubit/view.
- Task 9 implemented (2026-12-16): `CategoriesCubit` + sealed states and
  `AdhkarHomeView` — no app bar, section header with options action (callback;
  the sheet itself lands in tasks 11/12), 3-column grid of
  `AdhkarCategoryCard` (plain icon above centered two-line title; icons from
  `AppIcons` selected by category slug from `AdhkarCategorySlugs`), 200 ms
  fade-in skipped under reduce-motion, skeleton loading, error state with
  retry and an empty state via `AppStateContent`. 3 cubit + 5 widget tests;
  analyze clean, 124/124 overall. Next: task 10 reader view.
- Developer review of task 9 (2026-12-16): the fade-in moved out of the view
  into a shared core widget `AppFadeIn` (`core/widgets/animations/`; private
  `_FadeIn` deleted — its cost was negligible, the issue was duplication, and
  the reader cross-fade in task 10 reuses it); the slug-to-icon switch moved
  from the card widget to `presentation/utils/adhkar_category_icon.dart`;
  `maxLines: 2` became `AppConstants.max2`. Also added at developer request
  for on-device UI inspection: a TEMP `الأذكار` entry button on the placeholder
  home, the `/adhkar` home route, and the `CategoriesCubit` factory
  registration (early partial task-12 wiring; card/options callbacks are TEMP
  no-ops until tasks 10–12, entry removed at integration). Analyze clean,
  126/126 tests, debug APK builds.
- Developer review of the task-9 UI (2026-12-16): press feedback is now a fade
  like the buttons — core `AppPressable` rebuilt on `Listener` +
  `GestureDetector` + `AnimatedOpacity` (`pressOpacity06`, 100 ms, no ink
  splash anywhere; only adhkar uses it so far) with its own test; the real
  category card now matches the skeleton (icon in a circle frame, name below);
  the grid is 4 columns (`AppConstants.aspect55`).
- Developer review of the skeleton (2026-12-16): the loading state now renders
  the same widget tree as the loaded state — `AdhkarCategoryCard.isSkeleton`
  swaps only icon/text for placeholder boxes inside the identical padding/
  column, one shared grid delegate, and the real section header (static
  chrome, no options action while loading). Root cause recorded: `ui.md:32`
  already requires exact-dimension skeletons with static text rendered
  normally; the view was written without loading `ui.md`, hand-copying a
  parallel skeleton instead. Added the matching architecture-checklist gate
  item in this repo and in the canonical template (f repo, uncommitted there).
  Load-pattern decision:
  `AdhkarHomeView` is Stateless again — loading starts above the screen via
  `CategoriesCubit..load()` in the route's `BlocProvider.create` (same in
  tests), and the reader route in task 10 follows the same pattern. The
  performance difference is negligible either way; the win is dumb views.
  Analyze clean, 128/128.
- Developer review of the category card (2026-12-16): the outer card surface
  is removed entirely — the card is now only the circled icon + title on the
  scaffold background (matching the skeleton, no wasted surface area around
  it); the press fade still covers the whole content. Analyze clean, 128/128.
- Developer review of grid spacing (2026-12-16): row gaps and the
  header-to-first-row gap were far too large — cells were too tall
  (`aspect55`) with content centered in the slack, plus 12px row spacing
  and 16px under the header. Now `AppConstants.aspect68` cells, 8px row
  spacing, and 8px under the header (the same delegate/paddings drive
  skeleton and loaded states). Analyze clean, 128/128.
- Developer asked whether the card is exactly the old app's (2026-12-16): it
  was not — only dimensions had been adopted. The grid/cell now mirror
  `muslim_app`'s `azkar_categories_grid.dart` within sana tokens: bordered
  outer surface (secondary scaffold + inner divider frame, padding 6h/2v),
  1px row/cell dividers, cell padding 4h/6v, plain 24px icon (circle frame
  removed), 4px gap, reserved two-line label box (12px text scaled by
  textScaler x lh13 x 2) via the new `font12W700PrimaryLabel` style; the
  skeleton renders the same surface/rows with placeholder boxes. Column
  count stays 4 per the developer's earlier choice (old app: 3). Analyze
  clean, 126/126.
- Developer direction change (2026-12-16): no standalone adhkar/tasbeeh
  home screen — the adhkar section lives inside the main home instead.
  `AdhkarHomeView` became `AdhkarSectionView` (header + bordered card, no
  Scaffold), composed into the placeholder `HomeView` by the app router
  (home takes the section as a widget slot; TEMP callbacks until tasks
  10–12); the `/adhkar` route and temporary home entry button are deleted.
  The card scrolls internally with a ceiling of about 2.5 visible rows
  (next row peeks), has 8px under the header, and gains a trailing
  add-category cell (`إضافة ذكر`, creation flow is the custom-azkar phase).
  Side-padding note: card edges align with the header (both at the 16px
  screen inset) but content sits 11px further in due to the old card's
  inner margin (4) + padding (6) frame — left as-is pending developer call.
  Analyze clean, 127/127 (app smoke test updated for the composed home).
- Developer review round 2 (2026-12-16): fade-in animation deleted from the
  home grid (skeleton alone signals loading; core `AppFadeIn` + its test
  deleted as now-unused). Grid/cell dimensions adopted from the old app
  (`muslim_app` `azkar_categories_grid.dart`: cell padding 4h/6v, icon 24,
  gap 4, label font 12 on two reserved lines, ~1px row separation) mapped to
  sana tokens (`s4`/`s6` new, `s4` gap, `font12W700Primary`, row spacing
  `bw1`, column spacing `s8`, `aspect80` cells, 4px under the header); column
  count stays 4 per the developer's earlier choice (old app used 3). The
  circled-icon frame and skeleton parity are unchanged. Analyze clean,
  126/126.
- Developer review of tasks 3–5 (constants): JSON keys collected into
  `AzkarCategoryKeys`/`AzkarItemKeys`/`ReadingSettingsKeys` under
  `data/constants/`; font-size step range/default moved to
  `AppSpacing.adhkarFontSizeStepMin/Max/Default` (entity-owned statics removed,
  tests updated); `assets/` prefix centralized as `AppAssets.assetsRoot`.
  Analyze clean, 100/100. Root-cause note: the standards only ban raw literals
  in widgets and scatter keys rules per topic, with no umbrella data/domain
  rule and no constants item in the architecture checklist — a proposed
  `code-style.md` constants rule + checklist item (drafted in chat) awaits
  developer approval before the standards are edited.
- Standards amended with developer approval (2026-12-16): the constants-and-keys
  rule added to `code-style.md` (new section after Naming) and the literals
  checklist item to `architecture.md` — applied both in this project's
  `.agents/standards/` and in the canonical template at
  `D:/flutter_workspace/flutter_Projects/f/playbook/template/.agents/standards/`
  (identical placement; uncommitted in both repos, rides the next sana commit).
- Developer review round 3 (2026-12-16): the cell label is now a one-line
  `AppMarqueeText` (long labels marquee, short ones stay static, reduce-motion
  ellipsizes) with a one-line reserved label box; the section options icon
  always renders (never a skeleton); the app title was removed from the home;
  the clothes category is renamed `أذكار الثوب` / `الثوب` in `categories.json`.
  Icon sourcing: the old app's icons come from `solar_icons_flutter ^1.0.0`
  and `flutter_islamic_icons ^1.0.2` (both verified on pub.dev; the latter's
  `<3.0.0` SDK bound is language-versioned and resolves under Dart 3). Their
  adoption plus the release-size measurement is paused until the developer
  returns: baseline release AAB of the current sana build is 52.655 MB. The
  full old icon catalog and final icon choices are left for that round.
- Icon packages adopted (2026-12-16, developer asked for the old app's
  adhkar icons): `solar_icons_flutter ^1.0.0` + `flutter_islamic_icons
  ^1.0.2` added; `AppIcons` now mirrors the old app (Solar bold/outline for
  UI icons, Flutter Islamic icons for adhkar categories: sunrise for the
  combined morning/evening, tasbih hand after prayer, moon sleep, alarm
  waking up, mosque, hanger clothes, sajadah prayer supplications).
  Measured on real release AABs (52.655 -> 53.576 MB): +0.966 MB on the
  file, essentially all delivered; ~0.92 MB is Solar font families the
  icon tree-shaker does not shrink (four unused families plus the full
  Outline font stay bundled) while actually-used glyphs are only ~3.4 KB
  (Bold 2.9 KB + Islamic 2.5 KB). Same cost the old app pays. Also added a
  widget test proving the card scrolls internally with 20 categories.
  Analyze clean, 128/128.
- Developer review of the presentation structure (2026-12-16): the section is
  a widget used by the home, not a routed view, so
  `presentation/views/adhkar_section_view.dart` moved into
  `presentation/widgets/adhkar_home_section/` and everything used with it is
  grouped there and renamed with an `AdhkarHome*` prefix:
  `adhkar_home_section.dart` (`AdhkarHomeSection`),
  `adhkar_home_category_card.dart`, `adhkar_home_add_category_card.dart`,
  `adhkar_home_cell_shell.dart`; its test moved to the matching test folder.
  Empty `views/` folders removed. Analyze clean, 128/128.
- Developer review of the section structure (2026-12-16): the two near-identical
  cell widgets merged into one `AdhkarHomeGridCell` (a category card, or the
  trailing add cell when `category` is null) in a single file
  (`adhkar_home_add_category_card.dart` and `adhkar_home_category_card.dart`
  deleted); the hand-built row/divider loop replaced by a plain `GridView`
  (4 columns, fixed `mainAxisExtent` from the cell content height, 1px gaps
  over a divider-colored background to keep the separators, slots rounded up
  to full rows). The bordered surface and skeleton parity are unchanged.
  Analyze clean, 128/128.
- Developer review of the cell shell (2026-12-16): `AdhkarHomeCellShell` deleted
  (over-general: padding + icon + gap + a widget label with a hand-reserved
  label box). `AdhkarHomeGridCell` now renders icon and marquee label itself;
  the label sits in an `Expanded` and takes the remaining cell space, and the
  single `mainAxisExtent` (padding + icon + gap + one scaled label line) is
  computed once in the section. Analyze clean, 128/128.
- Skeleton approach unified on the old app's way (2026-12-16, developer
  confirmed `skeletonizer`): `AppSkeleton` now wraps `Skeletonizer` (shimmer
  colors/duration from `AppShimmerTheme` + tokens, solid bone under
  reduce-motion), and the adhkar cell has no skeleton mode at all — the
  loading state renders the real cell with fake data inside `AppSkeleton`.
  `AppSkeletonBox` deleted (no manual placeholder boxes anymore). Standards
  updated in this repo and in the canonical template: the skeleton rule now
  requires the real widget + `AppSkeleton`, plus a new press-feedback rule
  (fade via `AppPressable`, never an ink splash). Release AAB measured
  53.870 -> 53.943 MB (+0.073 MB). Analyze clean, 128/128.
- Developer review of the section file size (2026-12-16): split by
  responsibility. The bordered card surface became the reusable core
  `AppCard` (`core/widgets/app_card.dart`, with its own tests) for any card
  in the app, and the bounded category grid moved to its own
  `AdhkarHomeGrid` widget (`adhkar_home_grid.dart`); `AdhkarHomeSection`
  now only holds the state switch, the header, and the header+card
  composition. Analyze clean, 130/130.
- State previews for review (2026-12-16): a temporary golden generator
  (`test/preview/adhkar_states_preview_test.dart`, real Cairo/Solar fonts
  loaded) writes PNGs to `screenshots/adhkar/`; the loading state is
  generated first (`loading_state.png`). Delete the generator once the
  developer finishes reviewing states.
- Paused by the developer (2026-12-16): commit the current work, then wait for
  them before the icon-package adoption and the remaining plan-p1 tasks.
  Correction: the first checkpoint commit included all uncommitted work by
  mistake; it was undone (local, unpushed, nothing lost) and redone as
  `38781e2` with exactly the developer-selected files only. Everything else
  (including the `الثوب` rename in `categories.json`) stays uncommitted for
  review, so that checkpoint alone does not build.
- Committed the accumulated review work as `1830744` (2026-12-16, developer
  asked): icon-package adoption, `AppCard`, the home-section restructure,
  the unified skeleton, standards and plan updates. Analyze clean, 130/130
  before the commit.
- Task 10 implemented (2026-12-16): `AdhkarReaderView` under `views/` with
  reader widgets in `widgets/reader/` (header with back/title/options,
  progress strip with previous/next + read/total label over an animated
  33-dot strip, focused card with copy chip and per-item play/pause chip,
  virtue section under a divider, centered reading text scrolling inside
  the card, counter pill with circular counter + decrement + reset beside
  the hint). `ReaderCubit` gained the category-title lookup (copied text),
  playing-state tracking from the audio stream, and `togglePlayback`
  (play from the current card / resume / pause); font-size steps map to
  `AppSpacing.adhkarReadingFontSizes`; new `adhkar_*` l10n keys; `AppCurves`
  added. Exit uses `PopScope` + `AppDialog` confirmation only with started
  incomplete progress; completion shows a toast and auto-closes. Tests:
  +8 cubit, +2 clipboard/copy-text helpers, +15 view (tap targets, 200%
  text scale, long-text inner scroll); analyze clean, full suite 158/158.
  Not committed yet (commit on request).
- Developer review of task 10 (2026-12-16): navigation in the reader now
  goes through the project's `AppNavigationContextX` extension
  (`context.pop` / `context.pop(result)`) instead of raw `Navigator`
  calls (header back runs the same exit handler as the system back via
  `PopScope`, the exit dialog buttons, completion auto-close, and the
  empty-state back action). Hand-rolled implicit animations were
  replaced by two new core animation widgets in
  `core/widgets/animations/`: `AppCrossFade` (reduce-motion-aware fade
  switcher, used by the reader card switch and the counter number) and
  `AppAnimatedValue` (reduce-motion-aware tween builder, used by the
  dotted strip and the counter arc). The reader view tests now run under
  `GoRouter` (new `pumpRouterApp` helper in `test/helpers/pump_app.dart`).
  The home section's options button also got a 48x48 tap target.
  Analyze clean, full suite 158/158.
- TEMP review entry added (2026-12-16, developer asked): a demo button at
  the bottom of the home opens `/reader-demo` (bundled morning/evening
  category, ReaderCubit built from the registered deps) so the reader can
  be inspected on device. Clearly marked TEMP in `app_router.dart` plus a
  TEMP `adhkarDemoReaderEntry` l10n key; deleted together with the next
  commit (the developer says when). Debug APK builds; analyze clean;
  158/158.
- Developer review of the reader card and counter bar (2026-12-16): copy and
  audio controls are icon-only with no borders (audio sits beside copy),
  the counter hint text is gone, and the counter pill (ring + decrement +
  reset) moved to the start side. The TEMP demo entry, its route, and its
  l10n key were removed as requested. Committed as `302c38e`
  (feat(adhkar): add reader view and widgets (P1 task 10)).
- Task 11 implemented (2026-12-16): `AdhkarSettingsSheet` in
  `presentation/widgets/settings/` — presentational with local live state
  and settled changes reported through `onChanged`: haptics toggle,
  volume-counting toggle (disabled with an explanation off Android),
  font-size slider over the five steps with a live preview at the reading
  size. The reader's options action opens it in the shared
  `AppBottomSheet` and persists each change through
  `ReaderCubit.updateSettings` (a failed save shows an error toast). Home
  entry wiring rides task 12 (the home has no settings cubit yet).
  5 sheet tests + 1 reader entry test; analyze clean, 164/164.
- Task 12 implemented (2026-12-16): adhkar DI moved to
  `core/di/features/adhkar_di.dart` (`setupAdhkarDependencies`, called from
  the locator) registering the audio player, volume service, data source,
  both repositories, and the Categories/ReadingSettings/Reader cubit
  factories. `core/router/features/adhkar_router.dart` owns the adhkar
  fragments: the reader route `/reader/:categoryKey` (cubit created above
  the screen with `..load(key)`) and the home section composition that now
  opens the reader on a category tap and the shared settings sheet from the
  options action (through the new `ReadingSettingsCubit`; add-category
  stays TEMP until the custom phase). The reader disables the volume bridge
  while the settings sheet or exit dialog covers the counter and restores
  it afterwards (`ReaderCubit.setVolumeInterceptionActive`, synced on
  load, settings change, and close). Ruling: the plan's standalone
  `/adhkar` route and temporary home entry are obsolete since the section
  lives inside the home. 5 bridge tests + 3 settings-cubit tests; analyze
  clean, 172/172, debug APK builds. Not committed yet.
- Committed the wiring as `1d17079` (2026-12-16, developer asked) and ran
  task 13 on the developer's device (SM A226B, Android 13):
  `integration_test/adhkar_reading_test.dart` with the real app bootstrap
  and a recording fake audio player registered in GetIt. Three flows pass
  3/3: counting the sleep category to completion auto-closes the reader
  back to the home; changing the font step in the reader sheet survives
  leaving and reopening (a fresh cubit reads Hive back, slider at max);
  audio play starts the playlist, the second tap pauses, and manual
  navigation stops it. The integration test file is not committed yet.
- Device-review round (2026-12-16): haptics ported from the old app
  (`HapticFeedback.vibrate()` per count, double vibrate 200 ms apart on
  completion; `ReaderHapticKind` is now `count/completion`); manual
  navigation clears the playing state so the pause icon cannot stick;
  volume-button counting now defaults OFF (developer decision; spec line
  125 still says default on and needs the developer's own edit);
  `ReadingSettingsModel` fallbacks derive from `ReadingSettings.defaults()`;
  the counter ring mirrors the old app (56 ring, 4 px stroke, faint
  fingerprint cue, brand number, 32 check circle; new tokens `icon56`,
  `icon32`, `bw4`, `opacity40`, `font24W700Brand`, `AppIcons.checkCircle`);
  the copy and audio actions moved from the card top into the reading bar
  beside the counter; 7 glued basmala line breaks fixed in the bundled JSON
  (`after_prayer` 2, `morning_evening` 2, `sleep` 3) after scanning all 13
  occurrences (the rest are text starts or non-Quranic phrases); JSON
  validated and the diff is only `\n` insertions. Analyze clean, 173/173.
- Independent fresh-context review of P1 (2026-12-16, subagent over
  `3c0d44f..defb6af`): 0 Critical, 5 Important, 16 Minor. All five
  Important findings fixed in one pass with tests:
  (1) the on-device smoke test asserted the removed app title → now asserts
  the adhkar section;
  (2) volume interception stayed dead after backgrounding (native `onPause`
  clears it) → `ReaderCubit.resyncVolumeInterception` re-sent from an
  `AppLifecycleListener` on resume;
  (3) "reaching the end returns to the first incomplete zikr" (spec Part 1)
  was missing → `_navigate` wraps and the next control stays enabled;
  (4) the audio chip could stick at pause after the playlist ended →
  `AdhkarAudioPlayer.completedStream` added (just_audio processing state)
  and the cubit resets its playback session on completion;
  (5) the home settings sheet showed stale values after reading → the
  settings cubit reloads from storage before the sheet opens.
  Analyze clean, 176/176. Integration tests not re-run (the device
  disconnected during the session restart).
- Review minors deferred (developer to pick): fakes under lib/ instead of
  test/helpers; domain importing AppSpacing; dead code (AppShimmer + test,
  AdhkarCategorySlugs.all, currentIndexStream, AppSkeleton.enabled);
  AppPressable missing the 48x48 floor/single-finger guard ui.md promises;
  a failed settings save not reverting the sheet; decisions.md and the
  module/home READMEs not updated; skeleton placeholder literals and local
  magic numbers in the home grid; silent PlatformException in the volume
  channel; settings repository returning a bare entity; the integration
  test leaving persisted settings changed; no copy-success feedback.
  Recommendations: tests for the 9999 cap and no-completion-on-decrement,
  parallel reads in `load`, data-based `buildWhen` on the home section,
  plan staleness, and impl naming per the standard.
- Review minors addressed (2026-12-16, developer asked for all of them):
  test fakes moved to `test/helpers/`; the font-size step range is a
  domain constant (`ReadingSettingsLimits`) instead of a UI token; dead
  code removed (`AppShimmer` + test, `AdhkarCategorySlugs.all`, the unused
  `currentIndexStream`, `AppSkeleton.enabled`); `AppPressable` now
  enforces the documented 48x48 tap floor and counts pointers so a
  multi-finger press never sticks; a failed settings save reverts the
  sheet control (hosts return success); copy shows a success toast;
  skeleton placeholder literals and home-grid magic numbers replaced by
  tokens/l10n; the silent `PlatformException` in the volume channel is
  documented; the bare-entity settings read is recorded as a project
  override; `decisions.md`, the modules README, and the home README are
  current; the integration test restores its font step; reader reads run
  in parallel; the home section rebuilds on category data changes; cubit
  tests added for the 9999 cap and decrement-without-completion. One
  recommendation left open: renaming `JustAudioAdhkarPlayer` etc. to
  `...Impl` (no behavior gain, ripples through DI and tests). Analyze
  clean, 175/175. Integration tests not re-run (no device connected).
- Integration suite re-run on the device after the review fixes
  (2026-12-16, device reconnected): 4/4 passed (app smoke + the three
  reading flows), and the release APK was rebuilt and installed on the
  phone for the developer to try.
- UI tweaks from device review (2026-12-16): the home section card insets
  its grid top/bottom outside the scroll (s8 card padding + s8 cell
  vertical padding, so the row dividers get breathing room and the inset
  never clips while scrolling); the settings sheet's live font preview
  sits in a fixed-height box (h64, scale-down) so changing the size never
  resizes the sheet; `AppBottomSheet` reserves the system bottom inset
  below its scrollable as fixed clearance instead of inside the scroll
  padding, applying to every sheet while scrolling still works. Analyze
  clean, 177/177.
- Final UI round before the commit (2026-12-16, developer direction): the
  back chevron is `Icons.arrow_back_ios_new_rounded` (the framework mirrors
  it under RTL), `AppIconButton` replaced the last `IconButton`s on
  `AppPressable`, header icons align with the screen content edge, the
  settings preview reserves three max-size lines as a minimum (no
  scale-down, no clipping), the reader bar holds the free 64 counter plus
  one pill (decrement, reset, copy, audio with a 24-high inset divider),
  the card is text + virtue only, and the home grid's column separators
  are inset so they never meet the row separators.
- P2 started (2026-12-16, `plan-p2.md` approved by the developer with a
  reuse note recorded in the plan): domain task 1 done - `TasbeehItem`
  (immutable counter with the tap cycle, free cap, decrement/reset),
  `SavedTasbeeh` aggregate, `TasbeehRepository` contract, and the shared
  `AdhkarLimits` (`countCap`, now used by the reader too instead of
  `AppSpacing`). 6 entity tests; analyze clean, 183/183. Uncommitted.
- P2 tasks 2-3 done (2026-12-16): tasbeeh data layer (`TasbeehItemModel`,
  `SavedTasbeehModel`, `TasbeehRepositoryImpl` over one Hive key with
  tolerant decoding, fake in `test/helpers/`) and `TasbeehCubit` + sealed
  state (load/selection/count cycle/decrement/reset/add/edit/delete,
  serialized writes, silent per-item revert on failure, haptics through
  the shared `playAdhkarHaptics` extracted from the reader). 17 data tests
  + 11 cubit tests; analyze clean, 206/206.
- P2 tasks 4-5 done (2026-12-16): `TasbeehDotRing` (33-dot gauge, the
  count wrapped at 1000 in free mode, animated fill) and the home tasbeeh
  card (`TasbeehHomeCard` with the shared `TasbeehInitialCard` - presets
  with 33 and the create action - and `TasbeehSavedCard` - gauge, two-line
  zikr, continue action; loading is the boned real card). 4 + 5 widget
  tests; analyze clean, 215/215.
- P2 task 6 done (2026-12-16): `TasbeehView` (header with the settings
  sheet, list/create actions, focused card, counting pill) plus the
  shared counter widgets extracted from the reader (`AdhkarCounterTap`,
  `AdhkarCounterButton`), `TasbeehReadingCard`, and
  `TasbeehCubit.updateSettings` with the settings in the loaded state.
  7 view tests + 1 settings test; analyze clean, 223/223.
- P2 task 7 done (2026-12-16): tasbeeh validators, the saved-items sheet,
  and the create/edit form (`TasbeehFormSheet.show`): fixed 5-line text
  field, collapsed whitespace on save, header save enabled only while the
  fields are valid (new `saveEnabled` listenable and `onClose` on
  `AppBottomSheet`), and a discard confirmation when closing a dirty form.
  Tests across the validators, the items sheet, the form, and the sheet's
  live save action; analyze clean, 240/240.
- P2 task 8 done (2026-12-16): adhkar DI registers the tasbeeh repository
  and cubit factory; `adhkar_router.dart` adds the `/tasbeeh` route, the
  home tasbeeh card (a preset adds and opens the screen, create opens the
  form, continue opens the screen) and the screen's sheet flows (items
  list, create/edit form, delete confirmation); `HomeView` now takes
  generic `sections`. Returning from the screen reloads the home card
  (latest saved state). Analyze clean, 240/240, debug APK builds.
- P2 task 9 written (2026-12-16, not run yet):
  `integration_test/adhkar_tasbeeh_test.dart` (preset -> count ->
  remaining -> completion check -> new cycle -> persisted on the home
  card). Needs a connected device to run.
- P2 UI round from device review (2026-12-17, developer direction - reuse
  over rebuild): the counter bar is now one shared `AdhkarCounterBar`
  (reader: copy/audio actions; tasbeeh: edit/delete after the same
  divider), the screen header is one shared `AdhkarScreenHeader`, both
  screens render the same `AdhkarReaderCard` and `TasbeehDotRing`/preset
  chips, and the reader/tasbeeh views drop their duplicates. Home
  tasbeeh section: header with an icon+text create action (no outer
  card), presets or the saved card; the saved card is the ring + a column
  (bigger two-line text, primary continue button). The tasbeeh screen
  hides its list/create row until an item is shown. Items sheet:
  `AppCard` bounded at 5.5 items with inner scroll and dividers;
  selection is a text-color change only. Form: the target accepts four
  English digits only, the text is Arabic-only capped at 500 through
  input formatters (no visible counter), and both fields show live
  validation messages. `AppSectionHeader` gained a nullable
  `trailingMaxWidth`; `AppTextField` accepts `inputFormatters`.
  Analyze clean, 245/245. Integration tests not re-run (device gone).
- Independent P2 review (2026-12-17, fresh-context reviewer; range
  1cdb406..5f3d323): verdict Request changes — 4 Must fix, 3 Should fix,
  4 Optional. All verified in code and fixed with failing-first tests:
  the shared counter bar no longer blocks the tap-at-target cycle restart
  or free counting past 1000 (`incrementEnabled` override; tasbeeh enables
  at target and until the 9999 cap); deleting an item preserves the loaded
  reading settings (copyWith); volume-button counting now works on the
  tasbeeh screen (service subscription gated on screen visibility, cover
  count for sheets/dialogs, lifecycle resync, settings resync; the cubit
  defaults to invisible because it also serves the home section);
  select/add/edit/delete await persistence, roll back targetedly on
  failure (plus a corrective persist so memory matches storage), and the
  router/form report failures instead of false success. Writes are now a
  coalescing pump (bursts settle in at most two writes; a failed counter
  write reverts only the count on the latest item; `close()` awaits the
  pump). Presets/duplicates select the existing item; a dangling stored
  selection normalizes to the first item on load. The edit form seeds
  Save from initial validity, routes system back through the discard
  confirmation (PopScope), and guards double-submit including the exit
  animation. Skeleton mirrors the loaded actions; corrupt entries without
  a positive id/text are skipped on read; 200% text-scale tests added for
  the tasbeeh view and home saved card. The reviewer re-verified the fix
  set twice (remaining Should/Optional edges in the rollback and form
  were also fixed) and returned Approve. Analyze clean, 273/273. Device
  integration suite re-run after the fixes (2026-12-17): 5/5 passed on
  the SM A226B, including the extended tasbeeh flow (count to completion,
  then tap to restart the cycle).
- P3 plan drafted (`plan-p3.md`, 2026-12-17): custom categories, built-in
  overrides/restore, full-screen zikr form, reorder (spec Part 3). Approved
  by the developer 2026-12-17 (Gate 2, D1-D5 as proposed, sequential
  execution); implementation started the same day.
- P3 implementation (2026-12-17): all nine tasks done, committed locally
  (`7a01fc9`, `861103d`, `7e39efd`, `5582029`, `72f427a`, `d9a0251`). Editor,
  full-screen zikr form, reader session apply/clamping, reader options menu,
  home add tile with grid reload, and `AppDelayedSkeleton` in core. Device
  integration test `integration_test/adhkar_custom_test.dart` passed on the
  SM A226B (7/7 integration, 372/372 unit at that point).
- C7 final independent whole-P3 review (fresh context, 2026-12-17):
  returned With fixes (3 Important, 10 Minor). Fixed with failing-first
  tests: duplicate-name live message, 200% scale tests for the editor and
  zikr form plus a tap-target guideline test, 48 dp drag handle, second Save
  tap no longer pops, audio no longer stops on a no-edit editor visit,
  unawaited comment, zikr-form route guard (redirect when `extra` is
  missing), named error style for the required star, and one bottom inset in
  the zikr form. Deferred with reasons: route-args naming (plan-locked),
  editor delete/restore duplication (plan-specified), nullable custom
  repository in the reader (keeps old tests intact), delayed-skeleton
  collapse (the spec's anti-flicker behavior). Also renamed
  `JustAudioAdhkarPlayerImpl` (developer approved). Re-review verdict:
  Ready to merge: Yes. Analyze clean, 380/380.

- P5 closed 2026-12-18 (`12da8ab`): favorites pinning + full home long-press actions;
  custom-category icon is now an Islamic tasbih glyph. P6 cancelled. Device integration
  tests green on the SM A226B.
- Bundled religious texts approved by the named verifier محمود محمد (2026-12-18,
  developer-reported); the Part 8 bundled-text box is marked.

## In progress
- Reader/tasbeeh as card lists on `refactor` (2026-12-21, developer request based on the old
  azkar list): the reader is one `CustomScrollView` of per-zikr cards with no previous/next
  header; each card owns its counter, decrement, reset, copy, and audio; completing a zikr
  scrolls to the next incomplete one; volume-up counts the first incomplete and focuses it;
  per-card audio tracks the playing item and never resumes another card's playlist; the
  tasbeeh screen is the same list (stats card kept) with per-card counters, and its nav bar
  is removed. Spec Parts 1, 2, and 6 amended. `flutter analyze` clean, 716/716 tests.
- UI pass on `refactor` (2026-12-20, developer feedback): count cooldown (always-on
  minimum plus a letter-scaled switch, default on), the underline-sweep animation on
  the preset chips / continue action / sheet save / pick-time actions, the stats card
  reused on Home, the «اختر ذكر» hint removed, the zikr form turned into a bottom
  sheet without the virtue field and with an optional target, the dotted reader strip
  removed, prev/next labels previewing the dhikr, delete icons in the error color,
  cancel buttons dropped from confirmation dialogs, the card-colored app bar, and the
  settings sheet compaction. `flutter analyze` clean, 707/707 tests.
- Home header options on `refactor` (2026-12-20, developer feedback): the tasbeeh
  home header "＋ إنشاء سبحة" action became a three-dot icon opening the shared
  tasbeeh options sheet (reminder, settings, list, create — the same sheet the
  tasbeeh screen header opens), and the adhkar home header three-dot now opens
  an options sheet (settings, add category) instead of the settings sheet
  directly. Analyze clean, 698/698 tests.
- Duplication audit inventoried 2026-12-20 (developer-requested, `refactor` branch): the
  dialog/sheet findings plus a deeper pass over widgets, openers/dispatch, cubits, and
  data/domain were recorded in `docs/backlog.md` ("From adhkar duplication audit") and
  then implemented in one pass the same day (screen shell excluded by the developer):
  core `AppDialog.showConfirm`/`showDiscardConfirm`/`AppToast.showError`, shared
  `AdhkarMenuTile`/`AppPrevNextBar` (promoted to core)/`AdhkarSwitchRow`/`AdhkarReminderTimeRow`/
  `AdhkarVerticalDivider`/`AdhkarBorderedContainer`, `AdhkarSettingsSheet.show` and
  `showTasbeehReminderSheet` openers, `withVolumeCovered` on both counter cubits,
  shared notification-permission flags, `CustomAzkarData` entity helpers, generic
  `JsonSingleValueStore` for the six single-key repositories, shared JSON parse
  helpers, the unified Arabic field rule, and the shared dhikr form validation
  getters (`dhikr_form_validation.dart`, used by the zikr form and the tasbeeh
  sheet). Legitimate parallels (skeletons,
  scheduling algorithms, strict bundled models) were left separate.
- Integration phase (2026-12-18): P5 is closed (developer device check passed; Part 1
  lines 26-27 marked) and P6 (help dialog) was cancelled by the developer. Verified:
  format check clean, analyze clean, 456/456 unit/widget tests, and 10/10 device
  integration tests on the SM A226B (with notification, exact-alarm, and battery
  grants) plus the new favorites journey (1/1).

## Next
- Deferred by the developer (2026-12-18), to be done together later: the full screenshot set (Part 8 box 172) and a device integration test for the reminder permission-denied path.
- Merge `feature/azkar` into `develop` (local only; no push by agents).

## Open questions
- G-01…G-06 in `discovery.md` (slug, Out list, verifier name, phase order, Goal wording).
- Notification package capability in sana is `unverified` until pub.dev check at coding gate.

## Decisions made this session
- Deferred by the developer (2026-12-18): the screenshot set (Part 8 box 172) and the reminder permission-denied device test; both are captured/done together later.
- Route: new feature → full pipeline (orchestrator). Mode: requirements Light (old spec given).
- One spec for all adhkar components, implemented in phases (developer, 2026-12-16).
- Old code is reference only; only data/assets may carry over after review.
  (Project-wide decisions remain in `docs/decisions.md`.)

## Resume
- Branch: `feature/azkar` in repo root `C:\Sana-Islamic-Projects` (app: `sana-flutter`).
- Open first: `sana-flutter/docs/modules/features/adhkar/discovery.md`, then
  `sana-flutter/docs/modules/features/adhkar/status.md` (this file) and
  `C:\Sana-Islamic-Projects\chat.md` (pinned cycle + current reply).
- Old reference: `D:\flutter_workspace\flutter_Projects\muslim_app\docs\modules\features\azkar\spec.md`.
- Run/analyze/test (later stages): `dart format .`, `flutter analyze`, `flutter test` in `sana-flutter`.

## 2026-12-30 — Azkary content and home navigation change
- Source evaluated: `alheekmahlib/azkary` (commit `e6e82ccf7eb40fb67eb9118b11b413f22cbda0ae`), assets in `C:/Sana-Islamic-Projects/azkary/assets/content/`; `tib.json` deleted at the developer's request.
- Developer decisions recorded in `discovery.md` (round 2026-12-30): full replacement (11 groups / 133 categories / 274 items + 3 collections + 29 surahs / 56 duas), remove `source`/`virtue`/`grading`, merge `corrected`, Uthmani text for Quran items, string Azkary ids, home = quick shortcuts (7 defaults) + "إضافة ذكر" cell + five section cards with bottom sheets.
- Drafted `spec-azkary.md` (Gate 1 pending) and master `plan-azkary.md` (Gate 2 split pending, phases A1-A3). No code or asset changes in the app yet.
- Next: developer confirms Gate 1 (Open Questions AG-1..AG-4) and the phase split, then write `plan-azkary-a1.md` and implement A1.
