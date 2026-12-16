# Status: Adhkar

> **Updated:** 2026-12-16
> **Branch:** feature/azkar

## Phases
| Phase | Status (not planned / planned / in progress / blocked / verifying / done) | Branch | Notes |
|---|---|---|---|
| Requirements (Light) | in progress | feature/azkar | discovery.md drafted; Gate 1 confirmation pending |
| Spec (Gate 1) | not planned | feature/azkar | spec.md drafted only after scope confirmation |
| Plan & implement (Gate 2) | not planned | feature/azkar | One spec, phased: P1 reading+settings, P2 tasbeeh, P3 custom, P4 reminders, help last (proposed) |
| Verify & test (Gate 3) | not planned | feature/azkar | |
| Review (Gate 4) | not planned | feature/azkar | Fresh-context agent |
| Performance (Gate 5, if needed) | not planned | feature/azkar | |
| Close docs (Gate 6) | not planned | feature/azkar | Developer screenshots under `screenshots/adhkar/` |

## Done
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

## In progress
- Plan-p1 tasks 1-2 (audio + volume spikes) implemented; the C1 device check gates
  tasks 3-5. Ask-first decision outstanding: notification package + shared service
  approach (P4).

## Next
- After C1 passes: plan-p1 tasks 3-5 (domain, data, settings storage), then 6-13 per
  `plan-p1.md`, with format/analyze/tests per task and checkpoints C2/C3.
- The spike screen, spike route, and temporary home entry are removed when the reader
  lands (tasks 6/10) and composed properly at integration.

## Open questions
- G-01…G-06 in `discovery.md` (slug, Out list, verifier name, phase order, Goal wording).
- Notification package capability in sana is `unverified` until pub.dev check at coding gate.

## Decisions made this session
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
