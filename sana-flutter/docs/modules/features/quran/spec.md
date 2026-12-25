# Spec: Quran

> **Status:** Done (approved by developer)
> **Created:** 2026-12-25
> **Approved:** 2026-12-25 (by developer)
> **Note:** Ported from `D:\flutter_workspace\flutter_Projects\muslim_app` and adapted to `sana-flutter` project rules (Light and Dark themes, `gen-l10n`, `AppSpacing`, `AppConstants`, `core/widgets`, single `go_router`). All requirements approved and checked off by the developer on 2026-12-25.

## Goal
Let users open the full Quran reading experience from the top of the Home screen, navigate via shortcuts (index, bookmarks, guide), use customized reader controls (fonts, auto-scroll, single-ayah audio, ayah menu, tasmee with microphone permission), and return cleanly to Home.

**Domain layer for this feature:** yes (`InitializeQuranUseCase` encapsulates single-flight initialization and error mapping for the Quran library; `MicrophonePermissionService` lives in `core/services/microphone/` as a reusable service).

---

## Part 1: Home reading section
- [x] The Home screen displays a «قراءة القرآن» section at the top with four actions labeled «ابدأ القراءة», «الفهرس», «الفواصل», and «إرشادات».
- [x] The four actions sit in a fixed bordered toolbar with dividers between adjacent actions and do not scroll horizontally.
- [x] Each action centers its icon and single-line label with no filled background, scrolling long text gently inside its slot when needed.
- [x] Tapping «ابدأ القراءة» opens the Quran reader screen directly.
- [x] Tapping «الفهرس» or «الفواصل» opens the Quran reader and switches the library menu bottom sheet to the matching tab.
- [x] Tapping «إرشادات» opens a three-page help dialog illustrating ayah long-press, tasmee mode, and auto-scroll.

---

## Part 2: Quran reader and toolbar
- [x] While the Quran library initializes, the app shows no custom loading skeleton of its own (the library provides its own indicator once ready).
- [x] When initialization fails, the user sees an inline error message with a retry button that re-runs initialization cleanly.
- [x] The reader opens as a full pushed route above the Home screen and supports returning to Home via the top-bar back button or system back.
- [x] The top-bar back button shows the custom back-arrow icon above «رجوع», matching the compact icon and bold label treatment of neighboring toolbar actions in both Light and Dark themes.
- [x] The top bar hides the library's built-in menu and Tajweed buttons and displays app-styled «الفهرس» and «الخطوط» actions next to the back button, with «تسميع مفعل/معطل» and «التمرير مفعل/معطل» grouped on the opposite side.
- [x] Active and inactive states of tasmee and auto-scroll are reflected in their icon colors, label colors, and Arabic captions.
- [x] Tapping «الفهرس» opens the library menu bottom sheet without widget-tree inspection, and shortcuts resolve to the right tab whether the bar shows 3 tabs (index, search, bookmarks) or 2 tabs (search, bookmarks).
- [x] Tapping «الخطوط» opens the fonts download dialog styled with the app's Light and Dark theme tokens.
- [x] Tapping auto-scroll toggles automatic page scrolling, and leaving the reader stops auto-scroll immediately.

---

## Part 3: Index, bookmarks, ayah menu, and audio
- [x] In the index tab, each surah-number ornament uses the app's primary color with a contrast-safe numeral color in both Light and Dark themes.
- [x] In the bookmarks tab, color groups that contain saved items open expanded, and each row chevron points left in RTL.
- [x] Long-pressing an ayah opens a compact selection menu with full unclipped Arabic labels («صوت», «تفسير», «نسخ», «الفواصل»), a divider before the bookmark-color group, and smaller icon/label sizing.
- [x] Selecting ayah audio starts single-ayah playback and reveals the bottom audio controls only after playback is requested (ordinary page taps do not show the audio bar).
- [x] Deselecting the ayah ends the audio-control session and hides the bottom audio controls.
- [x] Leaving the reader stops any active ayah or surah playback without initializing the audio service if it was never started.

---

## Part 4: Tasmee, microphone permission, and local library maintenance
- [x] Tapping the tasmee action checks microphone permission first before activating tasmee mode.
- [x] When permission is not yet granted, the user sees a bottom sheet explaining why the microphone is needed with an allow action that requests system permission.
- [x] When permission is permanently denied or restricted, the bottom sheet shows the denied state with a button to open app settings, and automatically rechecks permission when the user returns to the app.
- [x] When permission is granted (immediately or after returning from settings), the sheet closes safely without popping the reader and activates tasmee mode.
- [x] Tasmee settings expose only the offline local model (migrating any previously saved online selection to local mode) with a centered download prompt, animated button, and progress/ready states.
- [x] When the user triggers recording from the microphone button before the local model is ready, completing the download from the settings sheet starts recording automatically (opening settings directly does not auto-start recording).
- [x] Tasmee toolbar actions display compact Arabic captions beneath their icons without widening the control bar.
- [x] Leaving the reader exits tasmee mode cleanly so the microphone session does not remain active.
- [x] The Quran library is kept as a vendored local package, and every intentional local patch, upstream version reference, and upgrade procedure is recorded in `docs/modules/features/quran/local_library_maintenance.md`.

---

## Part 5: Quality assurance
- [x] Cubits, use cases, shortcut mapping, and microphone permission service are covered by unit tests.
- [x] Every view state (loading, error with retry, ready, Home section, permission sheet states, help dialog) has a widget test, including the no-needless-scroll check where applicable.
- [x] Integration tests cover the key user flows (Home → reader → back, shortcuts, ayah menu/audio, tasmee permission flow).
- [x] Verified across supported screen sizes, orientations, Light and Dark themes, and text scaling (up to 2.0), including dialogs and bottom sheets.
- [x] Verified animation and motion, including transitions, marquee labels, and gesture-driven interactions.
- [x] Screenshots captured for every view and state (Light and Dark), stored under `screenshots/quran/`.
- [x] Feature README, `local_library_maintenance.md`, and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer / carried over from `muslim_app`; not part of this spec for now.
- Displaying or managing last-read progress outside the Quran library (the library retains its own behavior).
- Ayah-specific repeat control or changes to the library's internal initialization/error flow beyond the documented patches.
- Expanding tasmee behavior beyond the existing library feature (future dedicated plan).
- Khatmat tracking (future dedicated feature/plan).
- Measuring APK/AAB release size delta during this integration (explicitly waived by developer on 2026-12-25).

## Open Questions
- **Play Store Data Safety:** Adding `RECORD_AUDIO` and `INTERNET` will need a Data Safety / permission note review before the next Google Play upload (non-blocking for implementation).
- **Local Web debug:** `quran_library` 5.0.1 includes `sherpa_onnx` and `record`; Web local debug compatibility is currently `unverified` and out of shipped scope (Android only).
