# Discovery: Adhkar

> **Date:** 2026-12-16
> **Mode:** Light (old app spec given; constraint map + gap check; new proposals allowed by developer 2026-12-16, recorded as candidates C-07… with verdicts pending)
> **Stage:** Approved — Gate 1 passed 2026-12-16; spec.md is the source of truth, this stays as history. Re-opened 2026-12-21 for the reader-list round (see the last section).

Working document. After the spec is approved, `spec.md` is the source of truth; this stays as history.

## Inputs

Idea / notes / Figma / API / old spec (links or paths):

- Old project: `D:\flutter_workspace\flutter_Projects\muslim_app`
  - Feature code (reference only, never copied): `lib/features/azkar` (143 Dart files)
  - Old spec index: `docs/modules/features/azkar/spec.md` — 148 requirements total:
    reading 29 (`specs/reading.md`), custom azkar 17 (`specs/custom-azkar.md`),
    tasbeeh 34 (`specs/tasbeeh.md`), reminders 25 (`specs/reminders.md`),
    shared 43 (index). Status there: In progress; reminders/shared settings unverified there.
  - Old feature README + decisions D-001…D-039: `docs/modules/features/azkar/README.md`, `decisions.md`
  - Screenshots: `screenshots/azkar/` (70 files, light/dark pairs)
  - Tests (reference for behavior only): `test/features/azkar` (110 files)
- This project: `assets/json/azkar/` already vendored (24 files, same count as old).
- Sana intake read 2026-12-16: `.agents/standards/project.md`, `docs/decisions.md`,
  `docs/backlog.md` (empty), `docs/modules/README.md` (only Home listed).

Developer decision recorded 2026-12-16: **one big spec for all adhkar with its four components,
implemented in phases.** No code before Gate 1 approval.

## Constraints

| Constraint | Rules out | Requires |
|---|---|---|
| Android only shipped (iOS not shipped; web local-only debug) | iOS volume-button work, web/desktop behavior | Android behavior is the spec target; other platforms degrade/deferred |
| No backend for v1 (decision deferred by owner) | Accounts, sync, remote content, server push | Content ships in bundled JSON; updates ship with releases |
| Arabic only, RTL, gen-l10n | English strings, LTR-only layouts | Every string via l10n (ar), mirrored layout, font coverage |
| Hive via `LocalStorage` abstraction (`project.md`) | Direct storage calls from feature code | Feature adds its own storage keys; user data observable across restarts |
| Manual JSON models, no codegen | build_runner / json_serializable / freezed | Hand-written parsing of bundled + stored JSON |
| Single app-layer GoRouter (`docs/decisions.md` 2026-12-14) | Per-feature routers (old app had its own) | Routes declared centrally with path+name pairs |
| Fonts: Cairo (UI) + AmiriQuran (Quranic text); no UthmanTaha file | Assuming the old app's reading font | Font choice follows sana tokens at coding time |
| minSdk 24; text-scale clamp 0.8–2.0 at app root | Locking text scale to 1.0 | Reader/tasbeeh text in scrollables that grow; holds at 2.0 |
| Sana standards (tokens, `AppTextStyles`, sheets, toasts, skeletons) | Per-requirement token/layout rules | Standards-enforced items are not repeated as spec requirements |

## Candidate features

| ID | Feature | Category | Why | Effort | Depends on | Verdict | Reason |
|---|---|---|---|---|---|---|---|
| C-01 | Built-in reading: categories home, reader, in-session counter/progress, copy zikr (+virtue), completion + exit confirmation, loading/empty/error states | Core | The feature does not exist without it | L | C-02 | Proposed In | Developer: all four components in one spec |
| C-02 | Shared reading settings: font size (persisted), haptics toggle, volume-button counting (Android, on by default first open, explicit off kept) | Core | Reader/tasbeeh both depend on it; old spec shared section (43 reqs partly) | M (volume bridge: L-risk) | — | Proposed In | Native Android bridge = ask-first at coding gate |
| C-03 | Tasbeeh: home card (33-dot ring gauge), counter screen, presets, custom items CRUD, target cycles / free counting to 9999, persisted counts | Core | One of the four decided components | L | C-02 | Proposed In | Persisted across restarts (unlike reader) |
| C-04 | Custom azkar: custom categories CRUD + item reorder, built-in overrides (name locked; originals target-count edits only), restore, delete, full-screen zikr form | Core | One of the four decided components | L | C-01 | Proposed In | Stored override wins per key; restore = delete record |
| C-05 | Reminders: eligible categories only (4 daily built-ins + custom, max 5), form sheet, permission/battery/exact-alarm states, save/delete schedule consistency, tap opens reader, cleanup when category deleted | Core | One of the four decided components | L (risky) | C-01, C-04 (custom eligibility) | Proposed In (spec) | Needs notification package + native config + permission: ask-first before coding phase |
| C-06 | Help dialog (4 illustrated pages: tasbeeh counter/create, custom azkar open/form/reorder, haptics/volume) | Expected | Explains non-obvious interactions | S/M | C-01, C-03, C-04 entry points | Proposed In | Cheap once screens exist; build last |
| C-07 | Pin favorites: user pins built-in/custom categories into a favorites section on home; everything else keeps its stable order | Expected | Custom categories are unbounded while built-ins are ~23; pinning beats scrolling | S/M | C-01, C-04 | In (confirmed by developer 2026-12-16) | Agent proposal 2026-12-16 (developer allowed new ideas); confirmed at Gate 1, specified in Part 1 |
| C-08 | Morning/evening time badge: highlight (never reorder) morning/evening/waking-up/sleep categories by current time window | Nice-to-have | Surfaces the right category without moving places users memorized | S | C-01 | In (confirmed by developer 2026-12-16) | Agent proposal 2026-12-16; confirmed at Gate 1, specified in Part 1 |
| C-09 | Search across category titles (built-in + custom) | Expected | Only pays off if the catalog/custom list grows | M | C-01, C-04 | Later (confirmed 2026-12-16, in backlog) | Catalog is still small; revisit after custom ships |
| C-10 | Android home-screen widget: one tap opens the tasbeeh counter (or last-read category) | Differentiator | One-tap access without opening the app | L | C-03 | Later (confirmed 2026-12-16, in backlog) | Native widget work is ask-first; after core ships |
| C-11 | Bundled-text line-break pass: full basmala / full istia'dha before a verse is displayed on its own line (literal `\n` in the JSON text) | Expected | Keeps the basmala/istia'dha visually separate from the verse that follows | S (inventory + 1 likely edit) | C-01 | Proposed In (new suggestion) | Agent proposal 2026-12-16 (developer requested, inventory-first); verdict pending. Inventory: 19 full-phrase occurrences, 18 already followed by `\n`; 1 exception (`distress_worry.json` id 126, istia'dha followed by an instruction, not a verse). Partial-basmala du'as and quoted hadith wording are explicitly excluded |
| C-12 | Tashkeel-stripping pass: remove all Arabic vowel marks (U+064B–U+065F, U+0670) from non-Quranic bundled texts (`text` and `description`); Quranic texts keep full tashkeel | Expected | Developer wants plain (unvoweled) adhkar text while Quranic wording stays fully voweled | M (scripted + diff review) | C-01, C-11 | In (confirmed by developer 2026-12-16) | Developer requested this pass and confirmed the proposed definition on 2026-12-16; becomes a spec requirement verbatim in substance (non-Quranic text+description shown without tashkeel; Quranic texts keep full tashkeel). Inventory: 190/190 text entries carry tashkeel (11,690 harakat chars); 85 descriptions too. Proposed fully-Quranic keep-list = 18 entries (Ikhlas/Falaq/Nas ×4 files, Kursi ×4, Aaman ar-Rasul ×2). Mixed/fragment cases for the verifier: travel ×2 (Zukhruf fragment inside the riding/travel du'a), morning/evening Hasbi Allah ×2 (Tawba fragment). Execution: scripted strip + diff proof that kept texts are byte-identical and no non-mark character changed; named human verifier approves the classification before production |
| C-13 | New source evaluation: developer-selected categories (text, optionally per-item audio) from `Adhkar-json` (Hisn al-Muslim; 132 categories / 267 items / 184 MB audio) | Core (if selected) | Developer is evaluating this source as a replacement/supplement to the vendored 24 JSON files | L | C-01, C-11, C-12 (texts need transformation into the sana model; audio embedding vs. hosting undecided) | Selected v2 (cleaning executed in the `other/` copy 2026-12-16) | Developer requested full inventory + release-size report on 2026-12-16 (`source-audio-report.md`); Selection v2 recorded 2026-12-16: per-item audio only (full-category tracks excluded); with audio — 1 morning/evening combined + 27 after-prayer only (32 items, 17.94 MB at measured source 128 kbps stereo; cleaned then compressed 2026-12-16 to 32 kbps mono MP3 = 3.35 MB, −81%, originals backed up in temp); text-only — 2 sleep, 3 waking-up, merged mosque (10+11+12, confirmed), merged clothes (14–17, confirmed), merged prayer supplications (18–26, name أدعية الصلاة confirmed); deleted from the adopted copy — 13 adhan (entirely), ablution (6+7), home (8+9), and everything else unselected. Resulting types: 7 (2 with audio, 2 text-only singles, 3 text-only merged), 96 items. Selected audio is embedded in the app (no Supabase/hosting for audio; zip layer measured at ~2% and rejected) (recompression executed: source measured by ffmpeg at 128 kbps stereo 44.1 kHz; denoised before compression with ffmpeg `anlmdn` (pause noise-floor −51.4 → −64.4 dB RMS on the trial file, loudness preserved), then re-encoded locally to 32 kbps mono MP3 22.05 kHz = 3.35 MB total). Developer states (2026-12-16) he is certain of the rights — recorded as his assertion, not independently verified. Transformed in the `other/` copy on 2026-12-16: merged/renamed/cleaned into 7 final types (96 items), editorial markup removed, trailing annotations extracted to `description`, C-11 line breaks applied, C-12 tashkeel stripping applied outside Quranic spans, audio files renamed (`morning-evening_01..24`, `after-prayer_01..08`) with JSON refs updated — verifier approval still required before production. Restructured 2026-12-16 to the sana assets layout: one JSON file per type + `categories.json` index (order: morning/evening combined, after-prayer #2 renamed أذكار بعد الصلاة, sleep, waking-up renamed أذكار الاستيقاظ, mosque, clothes as أذكار اللباس, prayer supplications), global sequential item ids 1..96, single `adhkar.json` removed (backup in temp); listening trials in `audio-trials/` (original/64k/32k of morning-evening_01); stronger-setting trials regenerated from original only in `audio-trials/` on 2026-12-16; after listening, developer chose the smallest overall — the denoised MP3 32 kbps already applied to all 32 files (3.35 MB), no folder change; `audio-trials/` deleted after the choice. Data then copied into sana assets on 2026-12-16 (8 JSON files replacing the current azkar assets — git-recoverable — and 32 MP3s alongside the existing salawat audio); morning/evening reminder decided as two separate schedules |

Note: C-07/C-08/C-09 deliberately revisit two Proposed Out items below (search/favorites,
time-based suggestions). Gate 1 picks one side per item; nothing is decided yet.

Proposed Out (carried from the old spec, **pending developer confirmation for sana**, then to backlog):

- AI-generated azkar; saving daily reading progress between sessions; time-based category
  suggestions; statistics/streaks; search/favorites; backup/export of custom azkar;
  sharing azkar as image/link/importable format; keep-screen-on; cloud sync/accounts;
  volume-button counting in background/locked; volume-button counting on iOS/web/desktop.

## Implications

- C-05 notifications: permission-denied path must still allow deleting an existing reminder;
  scheduling failure must restore the previous reminder, never list one that is not scheduled;
  exact-alarm and battery-optimization guidance states on Android. Package capability in sana is
  `unverified` (no notifications package in `pubspec.yaml` yet; verify on pub.dev at coding gate).
- C-02 volume buttons: one count per physical press, volume unchanged while active, volume-down
  stops at zero, disabled when a sheet/route covers the counter or app is paused. Old app used an
  owned Android `MethodChannel` bridge (old D-023) — native edit is ask-first here.
- Storage: reader counters are in-memory per session (old D-005); tasbeeh items, custom/override
  records, reading settings, and reminder records persist locally and survive restart.
  Corrupt stored data falls back to a usable empty state with the unreadable payload backed up,
  never silently overwritten.
- Validation observable behavior: text fields need at least 3 Arabic letters; duplicate category
  names / tasbeeh texts rejected; counts capped at 9999; form Save lives in the sheet header and
  stays disabled until valid; closing a dirty form asks first.
- Feedback: skeleton loading (no page spinners), success toast only for one-shot mutations,
  error toast on failed user operations; failed counter increments revert silently.
- Content accuracy: bundled zikr/virtue texts are religious content — sensitive copy is never
  invented; human verification required (see below).

## Conflicts

| Conflict | Alternatives (trade-offs) | Recommended | Decision |
|---|---|---|---|
| Reminders In vs ask-first package/native/permission approvals | (a) Keep In spec, resolve package at coding gate; (b) move to Later | (a) — behavioral spec does not name a package | (a) confirmed by developer 2026-12-16 |
| Volume buttons In vs ask-first `android/` edit | (a) Owned Android bridge like old D-023; (b) third-party package; (c) drop | (a) | (a) confirmed by developer 2026-12-16 |
| One spec covering Tasbih (separate V1 name) vs folder naming | (a) `features/adhkar/` with tasbeeh as a Part; (b) two specs | (a) per developer's one-spec decision | (a) confirmed by developer 2026-12-16 (matches current project terminology) |
| Session-only reader progress vs persisted tasbeeh/custom data | (a) Keep old split; (b) persist reader progress too | (a) (old D-005) | (a) confirmed by developer 2026-12-16 |

## Platform differences

| Topic | Android | iOS | Web / Desktop | Choice (same / degrade / specific) |
|---|---|---|---|---|
| Shipped? | Yes (only shipped platform) | Not shipped | Web local debug only, never shipped | Android is the target |
| Volume-button counting | Active (native bridge) | Deferred in old spec | Not shipped | Platform-specific (Android) |
| Reminder exact alarm / battery guidance | Applies (states in old spec) | Does not ship | Does not ship | Platform-specific (Android); package behavior `unverified` |

## Content, legal, privacy

- Religious texts: bundled JSON (24 files already in sana `assets/json/azkar/`) — **needs human
  verification by a named verifier** (developer to name; Gate 1 question). Agent never invents
  or alters religious text.
- Licenses/attribution for texts and fonts: `unverified` — confirm with developer.
- Privacy: no accounts, no personal data collection in this feature (agent assumption from
  constraints; developer confirms at Gate 1). No store-form impact expected unless notifications
  permission copy adds declarations at coding time.

## Gap check

| # | Finding | Class (Blocker / Ask / Assume / Note) | Proposed default | Resolution |
|---|---|---|---|---|
| G-01 | Docs folder slug: project terminology is `Adhkar`, old app used `azkar`; branch already `feature/azkar` | Ask | Folder `features/adhkar/`; branch name unchanged | Resolved 2026-12-16: developer agreed — slug matches current project terminology |
| G-02 | Proposed Out list above not yet confirmed for sana | Ask | Old Out list stays Out; then appended to `docs/backlog.md` | Resolved 2026-12-16: developer confirmed the Out list; items appended to `docs/backlog.md` |
| G-03 | Named human verifier for bundled religious texts | Ask | Developer names verifier before production; spec draft can proceed | Resolved 2026-12-16: verifier is محمود محمد |
| G-04 | Notification package/native capability in sana unknown | Assume | Spec stays behavioral (no package named); verify + ask-first at coding gate | Accepted by developer 2026-12-16 |
| G-05 | Phase order inside the one spec | Ask | P1 reading+shared settings, P2 tasbeeh, P3 custom azkar, P4 reminders, help last | Resolved 2026-12-16 (confirmed, with the help dialog postponed entirely to the final stage) |
| G-06 | Reading font family for azkar text under sana tokens | Note | Decided by tokens at coding (Cairo UI text; AmiriQuran is for Quranic text) | Accepted by developer 2026-12-16 (note only) |

No Blocker for drafting `spec.md` after the Gate 1 scope confirmation; G-02/G-03 must be answered
in Gate 1 (Goal/Out of Scope/Open Questions come from the developer).

## Questions

Numbered, at most 5 per round, each with a recommended default.

1. Confirm the proposed cut: C-01…C-06 In, proposed Out list Out? Default: yes.
2. Confirm folder slug `adhkar` (branch stays `feature/azkar`)? Default: yes.
3. Who is the named human verifier for the bundled religious texts? Default: developer names before production.
4. Confirm phase order P1 reading+settings → P2 tasbeeh → P3 custom → P4 reminders → help last? Default: yes.
5. Confirm Goal wording carried from old spec ("browse/read adhkar with a counter, manage own categories, count tasbeeh locally without an account")? Default: yes.

---

## Round 2026-12-21: reader as a list (re-opened)

> **Developer request 2026-12-21:** adopt the old app's azkar list (one scrolling list, a counter inside every card) instead of the single focused card with previous/next. The shared card components also serve the tasbeeh screen, and the developer accepted that the tasbeeh changes to match. This section records the round; `spec.md` stays the source of truth once amended.

**Inputs:** developer notes 2026-12-21; reference `D:\flutter_workspace\flutter_Projects\muslim_app\lib\features\azkar\presentation\widgets\azkar_list_content.dart`, `zikr_card\zikr_item_card.dart`, `zikr_counter.dart`, `zikr_actions_row.dart`, `pages\azkar_list_view.dart`.

### Constraints carried

| Constraint | Rules out | Requires |
|---|---|---|
| Offline bundled audio, no backend | Remote audio or streaming | Per-item `audioAsset` from bundled JSON |
| Arabic only, RTL, Android only | Platform-specific list behavior | One list layout for all shipped targets |
| Reader counters are session-only | Persisting per-card counts | In-memory counts keyed by item id |
| Screen padding tokens inside the scroll | Outer padding around the list | `screenPaddingX` as sliver padding, `screenBottom` after the last card |
| No clipping before the card border | Inner scroll wrapped in padding | Cards grow in the list; the list owns the scroll |

### Candidate features

| ID | Feature | Category | Why | Effort | Depends on | Verdict | Reason |
|---|---|---|---|---|---|---|---|
| R-01 | Reader becomes a scrolling list of every zikr card (SliverList), previous/next header removed | Core | The requested shape; the list is the reading surface | M | — | Proposed In | Developer 2026-12-21 |
| R-02 | Counter, decrement, reset (with confirmation), copy, and audio play inside each card | Core | Every action belongs to its item | M | R-01 | Proposed In | Developer 2026-12-21 |
| R-03 | Completing a zikr scrolls directly to the next incomplete one | Expected | The developer asked for guidance instead of a blind scroll | S | R-01 | Proposed In | Developer 2026-12-21 |
| R-04 | Audio targets the tapped card: never resumes another card's playlist; the active card is tracked | Core (bug) | Play on A, pause, play on B currently resumes A | M | R-02 | Proposed In | Developer 2026-12-21 |
| R-05 | Keep the approved auto-continue playlist with active-card tracking | Expected | Part 6 already approved auto-continue | S | R-04 | In | Developer 2026-12-21: auto-continue stays; starting on another card stops the old playlist and starts there |
| R-06 | Read/total progress label | Nice-to-have | The strip was the only progress text | S | R-01 | Out | Developer 2026-12-21: the progress counter is removed; the tasbeeh statistics stay |
| R-07 | Tasbeeh follows the shared card (in-card counter) | Expected | Shares the card and counter components | M | R-02 | In | Developer 2026-12-21: the tasbeeh changes with the shared components |
| R-08 | Whole card body taps to count (actions excluded) instead of the ring only | Expected | The old app counts on the card; easier with a list | S | R-02 | In | Developer 2026-12-21: the whole card except its buttons |
| R-09 | A completed card stays in place, dimmed with its check, still countable above target | Expected | Matches the approved above-target rule | S | R-02 | In | Developer confirmed 2026-12-21 |
| R-10 | Tasbeeh screen becomes a full list like the reader | Expected | Full symmetry | L | R-07 | In | Developer 2026-12-21: exactly like the reader; tasbeeh statistics stay |

### Conflicts

| Conflict | Alternatives (trade-offs) | Recommended | Decision |
|---|---|---|---|
| Approved non-scrolling reader vs a scrolling list | (a) List owns the scroll; card grows. (b) Keep the inner card scroll. | (a) | Pending developer confirmation (implied by the request) |
| Auto-continue audio vs per-card play buttons | (a) Keep auto-continue, track the active card. (b) Play only the tapped item. | (a) | Question 4 |
| Volume buttons count the first incomplete item | (a) Keep. (b) Count the visible card. | (a) | Keep (existing approved rule) |

### Gap check

| # | Finding | Class | Proposed default | Resolution |
|---|---|---|---|---|
| R-G1 | Tasbeeh scope when the shared card changes | Ask | Visual card + in-card counter only; keep its flow | Question 1 |
| R-G2 | Progress label after the header removal | Ask | Drop it; the list and completion dialog communicate progress | Question 2 |
| R-G3 | Count tap target in a card full of buttons | Ask | Card body above the action row (text + ring) | Question 3 |
| R-G4 | What happens to audio when another card's play is tapped | Ask | Stop the old playlist and start at the tapped card | Question 4 |
| R-G5 | Audio keeps playing while focus scrolls to the next incomplete item | Assume | Yes: the playlist is a session, the scroll is guidance | No change |

### Answers (2026-12-21)

1. Tasbeeh scope: **full list exactly like the reader** (R-10 In); the tasbeeh statistics stay.
2. Progress label: **removed** (R-06 Out).
3. Count tap target: **the whole card except its buttons** (R-08 In).
4. Audio: **auto-continue stays**, and starting playback on another card stops the previous playlist and starts from that card; playback continues until stopped or another card starts (R-05 In).
5. Completed card: **stays in place, dimmed with a check, still countable above the target** (R-09 In).




## Round 2026-12-30: Azkary content and home navigation (new change)

Source evaluated: `alheekmahlib/azkary` (commit `e6e82ccf7eb40fb67eb9118b11b413f22cbda0ae`), content downloaded to `C:/Sana-Islamic-Projects/azkary/assets/content/`. Comparisons with the current 5 categories / 83 items were done during intake only; the developer declined a text-by-text comparison because the old content is not kept. The developer confirmed the religious review is done and the rights to use the content are obtained (2026-12-30).

Content inventory: `adhkar.json` 274 items (`hisn-001`...), 11 groups / 133 categories in `categories.json`, 3 shelves / 9 categories / 106 adhkar in `collections.json`, 29 surahs / 56 duas in `quran_duas.json`. `uthmani` exists on 8 adhkar (6 typed `quran`, 2 not typed) and on 53 collection items; `lead` exists on 2 items (`hisn-001`, `hisn-025`); `hisn-161` is typed `quran` without Uthmani text. `tib.json` (14 chapters / 58 pages) was deleted at the developer's request.

| ID | Item | Effort | Depends on | Verdict | Reason (developer, 2026-12-30) |
|---|---|---|---|---|---|
| A-01 | Replace bundled adhkar content with Azkary (11 groups / 133 categories / 274 items) | M | — | In | Full replacement; old content not kept |
| A-02 | Collections (ruqyah, duas, family shelves and 106 adhkar) | M | A-01 | In | Developer selected all three shelves |
| A-03 | Quranic duas (29 surahs / 56 duas) | M | A-01 | In | Developer selected; displayed as Quran |
| A-04 | Home quick shortcuts with 7 defaults (cat-001, cat-002, cat-003, cat-018, cat-029, cat-027, dua-jawami) | M | A-01 | In | Developer selected; user can pin/unpin more |
| A-05 | "إضافة ذكر" icon + text at the end of the shortcuts | S | A-04 | In | Like the current add action |
| A-06 | Section cards: حصن المسلم + 3 shelves + الأدعية القرآنية | M | A-02, A-03 | In | Developer layout |
| A-07 | حصن المسلم bottom sheet with 11-group toggle list, then categories | M | A-01, A-06 | In | Developer layout |
| A-08 | Collection sheets list their categories directly (no group toggle) | S | A-02, A-06 | In | Developer layout |
| A-09 | Uthmani text shown for Quran content; any item with Uthmani is Quran; `hisn-161` stays normal text | S | A-01 | In | Developer confirmed |
| A-10 | Remove `source`, `virtue`, `grading`; merge `corrected` into `text` | S | A-01 | In | Developer: do not want source or virtue |
| A-11 | Stable Azkary string ids; old pins/reminders/built-in edits ignored; custom categories kept | M | A-01 | In | Developer approved |
| A-12 | Tib (الطب النبوي) content and screen | S | — | Out | Developer: asset deleted, not in the app |
| A-13 | Splitting adhkar/categories files or lazy-loading the main adhkar content | S | — | Out | Data is small; no benefit |
| A-14 | Comparing new and old content text-by-text | S | — | Out | Old content not kept |
| A-15 | Favorites feature beyond pinning | M | — | Out | Developer does not want favorites |

### Gap check (assumptions to confirm at Gate 1)

| # | Finding | Class | Proposed default |
|---|---|---|---|
| AG-1 | Where custom categories appear on the new home | Ask | Cards beside the section cards; tap opens the reader |
| AG-2 | Quranic duas grouping in the sheet and reader | Ask | Sheet lists 29 surahs; reader shows all duas of the surah under the surah header |
| AG-3 | Default shortcuts vs saved pins | Ask | Defaults show until the first pin/unpin; then the saved list replaces them |
| AG-4 | Edit/restore scope for built-in categories | Ask | Applies to all 171 bundled reader categories with string ids |
| AG-5 | Surah banner for adhkar Quran items | Assume | No surah header (surah data is removed with `source`); Quranic duas keep the surah header |

### Decisions
- D-A1: Content source is the Azkary library after cleaning; `tib.json` excluded (developer, 2026-12-30).
- D-A2: String Azkary ids replace integer item ids; old persisted references to old built-in content are dropped, custom categories stay (developer, 2026-12-30).
- D-A3: Home uses quick shortcuts + section cards + bottom sheets instead of the category grid (developer, 2026-12-30).
