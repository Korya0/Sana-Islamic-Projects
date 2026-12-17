# Plan P1: Reading + shared settings + audio

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 lines 20–22, 32–46; Part 5 lines 124–127, 133, 138, 140; Part 6 lines 148–151; Part 7 lines 159–162 (render stored text unchanged); Part 8 line 171 subset (reading/settings/audio integration). Deferred by phase: custom ordering/management/long-press/reader contextual actions -> P3; favorites pin + time badge -> P5.
> **Approved by developer:** 2026-12-16 (Gate 2 — plan-p1 approved; volume bridge, assumptions, and `just_audio` at the measured size all confirmed). Tasks 1–2 (spikes) implemented and C1-passed on a real device 2026-12-16 (developer confirmed playback auto-continue and volume-button counting); spike UI removed the same day. Tasks 3–5 implemented 2026-12-16 (entities + contracts, bundled data layer + fakes, settings storage); next: task 8 reader cubit (task 6's audio service and task 7's bridge already exist from the spikes). Task 8 implemented 2026-12-16 (16 cubit tests). Task 9 implemented 2026-12-16 (categories cubit + home grid view; routing/wiring in task 12). Task 10 implemented 2026-12-16 (reader view + widgets; cubit gained playback and title lookup).

## Needs first
- [x] Add `just_audio ^0.10.6` to `pubspec.yaml` — approved by developer 2026-12-16 (size accepted: +1.591 MB on the AAB file, ~+0.56 MB delivered per device; native MediaPlayer alternative declined). Verified on pub.dev: Flutter Favorite, verified publisher, asset + playlist playback on Android; bundled assets need no INTERNET permission. Probe builds hit the Kotlin incremental-cache failure in `:audio_session` until `kotlin.incremental=false` (probe only) — sana reproduced it; `kotlin.incremental=false` added to `android/gradle.properties` on 2026-12-16 and the debug APK builds.
- [x] Owned Android volume-button bridge in `MainActivity.kt` (channel `sana/volume_buttons`, old-app D-023 pattern; activity stays plain `FlutterActivity`) — approved by developer 2026-12-16.
- [x] Assumptions approved by developer 2026-12-16: audio auto-continue does not move the reading card; reader reset = current item only; reader font family = Cairo (sana tokens, per discovery G-06).

## Owns
`lib/features/adhkar/**`, `test/features/adhkar/**`, `integration_test/adhkar_*`; feature wiring files `lib/core/di/features/adhkar_di.dart`, `lib/core/router/features/adhkar_router.dart`. Shared-file edits are listed under Handed to integration and applied at the P1 checkpoint under this plan's approval.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Audio spike: tiny prototype behind a feature service interface — play one bundled asset, auto-continue to next, stop on navigate/exit; developer listens on device | Part 6 lines 148–151 | Device manual listen (= C1) + `flutter test test/features/adhkar/` (interface fake) — implemented 2026-12-16; device part passed (C1) | M |
| 2 | Volume-bridge spike/foundation: Dart service skeleton + Android channel skeleton (`setEnabled`, `onVolumeButton` up/down, consume repeats, safety-off on pause) | Part 5 lines 125–127 | Device manual (= C1) + fake-channel unit test — implemented 2026-12-16; device part passed (C1) | M |
| 3 | Domain: `AzkarCategory`, `AzkarItem`, `ReadingSettings` entities + repository contracts (domain layer per spec line 10) | Part 1/5/6 data shapes | `flutter test test/features/adhkar/domain` — done 2026-12-16 | S |
| 4 | Data: manual JSON models, bundled data source over injected `AssetBundle` (categories + per-key file; normalize `audio/...` -> `assets/audio/...`), repository impl returning `Result`, fake repository | Part 1 lines 20, 32; Part 7 lines 159–162; Part 5 line 140 | `flutter test test/features/adhkar/data` — done 2026-12-16 | M |
| 5 | Settings storage over `LocalStorage`: font-size step, haptics on/off, volume counting (default on Android first open, explicit off kept); corrupt payload -> defaults, payload preserved | Part 1 lines 45–46; Part 5 lines 124–125 | `flutter test test/features/adhkar/data` — done 2026-12-16 | S |
| 6 | Audio service on `just_audio`: per-item play/pause, playlist auto-continue where audio exists, stop on manual navigation/exit; fake player for tests | Part 6 lines 148–151 | `flutter test test/features/adhkar/data` + device manual | M |
| 7 | Volume counting service: active-counter registration, up = +1 / down = −1 (min 0), bridge enabled only while a counter screen is foreground; no-op + disabled explanation off Android | Part 5 lines 125–127 | `flutter test test/features/adhkar/` + device manual | S |
| 8 | Reader cubit + sealed states: session-only counters, prev/next, completion cross-fade to first incomplete, end behavior, exit-confirmation decision, completion event once, haptic hooks, cap 9999 | Part 1 lines 32–41; Part 5 lines 124, 133 | `flutter test test/features/adhkar/presentation/cubits` — done 2026-12-16 | M |
| 9 | Home cubit + view: categories grid (icon above centered two-line title), 200 ms fade (skipped reduce-motion), skeleton loading, error+retry, no app bar, options action in section header | Part 1 lines 20–22; Part 5 line 138 | `flutter test test/features/adhkar/presentation` — done 2026-12-16 | M |
| 10 | Reader view + widgets: non-scrolling screen, card-internal scroll for long text, virtue divider, copy chip + formatted-copy helper, dotted progress strip + read/total label, counter pill (counter/decrement/reset), per-item play/pause | Part 1 lines 32–41; Part 6 lines 148–151 | `flutter test test/features/adhkar/presentation` — done 2026-12-16 | M |
| 11 | Shared settings sheet (reused home + reader): font-size controls with live preview below haptic + volume controls, toggles wired to task 5/7; contextual edit/restore/delete entries arrive in P3 | Part 1 lines 38, 45–46; Part 5 lines 124–125 | `flutter test test/features/adhkar/presentation` — done 2026-12-16 (sheet + reader entry; home entry wiring with task 12) | M |
| 12 | Wiring: `setupAdhkarDependencies`, `/adhkar` + reader routes (by category key), aggregator one-liners, temporary home entry link, `adhkar_*` ARB block | Enables Parts 1, 5, 6 in the running app | `flutter analyze` + `flutter test` — done 2026-12-16 (standalone `/adhkar` route and temp home entry obsolete: the section lives in the home) | S |
| 13 | Integration test: home -> reader -> count to completion -> auto-close; settings survive simulated restart; audio play/stop with fake player | Part 8 line 171 subset | `flutter test integration_test/adhkar_reading_test.dart` — done 2026-12-16 on the developer's device (SM A226B, Android 13): 3/3 | M |

## Checkpoint
- C1 (after tasks 1–2): on device, hear bundled playback auto-continue and stop on navigation; press volume buttons in the spike and confirm the device volume does not change.
- C2 (after tasks 3–12): `flutter run` -> temporary home entry -> `/adhkar` grid -> open morning/evening -> count, decrement/reset, copy, play audio, change font/haptics/volume settings, restart and confirm settings persist while reader counters reset; exit mid-reading shows the confirmation.
- C3 (after task 13 + full `flutter test`): P1 ready for code review; spec `[ ]` untouched (developer marks).

## Handed to integration
- `pubspec.yaml`: `just_audio` line only (later also the icon and skeleton packages, developer-approved 2026-12-16). `storage_keys.dart`: three adhkar keys. `service_locator.dart`: one setup call. `app_router.dart`: adhkar route list + temporary home entry (removed when the real home is composed). `app_ar.arb`: `adhkar_*` block (+ gen-l10n). `app_text_styles.dart`/icon tokens: reader size-step styles and category icons.

## Risks
- `just_audio` Android asset-playlist behavior unverified on device -> task 1 spike first; stop and re-ask if it fails.
- Volume interception varies by OEM/focus -> task 2 spike; consume only `ACTION_DOWN` with `repeatCount == 0`, safety-off in `onPause`.
- Reader completion/auto-close is the subtlest behavior -> cubit tests written with task 8, not after.
- Bundled texts stay unapproved for production until verifier محمود محمد + the Part 7 diff check (Part 8); P1 changes no text. Superseded 2026-12-16: the developer (the named verifier) approved the presentation edits (basmala line breaks, repetition notes) made during P1.
