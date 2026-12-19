# Quran feature — owner requirements (transcribed 2026-12-20)

Owner selections from the feature/source tables presented in repo-root `chat.md`
(sources: `rn0x/Quran-Data` and the `alheekmahlib/quran_library` Flutter package).
Transcription of owner-stated selections only. Implementation path chosen
2026-12-20: own feature on Sana architecture, layout-identical single-font
rendering from evaluated data assets (see `discovery.md`). Hard constraints
(no backend; minimal size growth both in store download and on device) are
listed under Hard constraints below.

## A — Text, display, reading

- Display the Quran **exactly like the printed mushaf**: same layout, same 604 pages, same position of every word. Clarified 2026-12-20: the complete Quran must be **bundled in the app, present from the first launch, with no on-demand download packs** — at the smallest possible size (see Hard constraints). Glyph-identical Madinah page fonts (65 MB) are therefore **rejected** by the owner. **Confirmed by the owner on 2026-12-20:** layout-identical rendering with a single font is exactly what he wants — same words, same 604 pages, same word positions and ayah separators as the mushaf; the font itself does not need to be the Madinah print font.
- Real tajweed coloring in the text.
- Surah-name banner: wanted.
- Basmala in a special font (except Surah At-Tawbah): low priority; do it only if cost is low.
- Ayah separators exactly like the real mushaf.
- Font-size adjustment (A8): agreed, but the primary goal remains exact mushaf rendering.
- Page rendering approach (owner suggestion, agreed): fixed design-size page
  template scaled to screen width; line breaks predetermined by the layout
  data; justified lines fill the page width like print (kashida vs word-spacing
  delta to verify visually in the first renderer milestone).
- Font check agreed: verify AmiriQuran (already bundled) renders all Uthmani
  marks correctly; add the single alternative font (0.28 MB) only if needed.
- Dark and light modes: both.
- Daily ayah (A10): not now.

## B — Navigation, search, bookmarks

- Surah list: agreed.
- Surah info sheet: agreed.
- Juz' / Hizb navigation: include only if simple; not important if hard.
- Search in ayah text ignoring tashkeel: agreed.
- Search by name / surah number / page number: agreed.
- Highlight search results: agreed.
- Bookmarks: strongly agreed.
- Last reading position: agreed.
- Index / contents list: agreed.
- Recent-surahs list (B10): **not explicitly decided** — the owner agreed the
  index/contents list but did not name B10 specifically; treated as
  undecided pending owner confirmation.

## C — Tafsir, translation, word/ayah info

- Exactly **one** tafsir: **As-Saadi**, ayah-by-ayah.
- Tafsir display: bottom sheet only. No side panel. Inline tafsir display:
  not selected.
- No translation and no non-Arabic language content at all.
- Tapping a word for meanings/tasreef/eerab/qira'at: only if easy; not important if hard.
  **Evaluated 2026-12-20: deferred** — the data is downloadable and ready, but
  the word-info sheets are medium-to-large UI/integration work, so per the
  owner's condition it is out of the initial scope.
- Single-word audio: **no** — playing the whole ayah is enough.
- Copy/share ayah: agreed.
- Sajda markers and rulings: agreed.

## D — Audio (reciters, ayahs)

- Agreed on all D items: full-surah recitation by sheikhs (158 reciter+riwaya
  list, with backup streaming sources), ayah-by-ayah audio (12 reciters),
  repeat/loop, playback speed, resume last audio position,
  full player screen, sleep timer.
- Clarified 2026-12-20 (later): **audio is online streaming only — the owner
  does not allow offline audio downloads** (D8/D9 rejected). The tasmee model
  download below is the only permitted download, because it is the offline
  engine's data, not audio content.
- Background/lock-screen playback (D10) was agreed as a feature, and the owner
  confirmed approval in principle on 2026-12-20. Its platform changes
  (audio_service package + Android `MainActivity` edit) remain subject to the
  project ask-first rule at implementation time for dependencies and `android/` edits.

## E — Tasmee (recitation check) and memorization

- Agreed on all E items, **except** server-based tasmee, which conflicts with
  the no-backend constraint below. Confirmed 2026-12-20: **offline on-device
  tasmee only** is what the owner wants.
- Applicable therefore: offline on-device tasmee (sherpa_onnx engine in-app +
  downloaded model), hide-verse memorization test, khatmah tracker. Simple
  system speech-recognition tasmee is **fallback only** (see below), not a
  planned stage.
  License constraint (Quran-Lab NPL-1.2 §3): the tasmee feature must remain
  **free of charge and free of advertising** — charging or ads on the feature
  terminates the license. Recorded as a standing constraint if monetization
  is ever planned.
  Note: the offline AI model is a one-time ~73 MB device download (not APK
  size). Owner confirmed on 2026-12-20 that he understands and accepts this
  size — offline tasmee is mandatory for him and there is no alternative.
  Clarified the same day: the model (73 MB, downloaded once after install,
  user-triggered) is distinct from the sherpa_onnx engine libraries (~30.6 MB
  raw for arm64), which ship **inside** the app because executable native
  libraries cannot be downloaded outside Google Play. Owner accepted on 2026-12-20 that the engine ships in-app ("we'll have to do
  this"); the lighter system speech-recognition alternative (no engine size,
  lower accuracy, not guaranteed fully offline) remains a fallback only if
  revisited.

## F — Extra display modes / extras

- Auto-scroll: agreed.
- Everything else (dual page, programmatic highlighting, multi-select, font
  picker, custom number converter): postponed / not important now.

## Hard constraints stated by owner

- **No backend at all.**
- **Do not raise the actual app size much at all — clarified 2026-12-20: this
  applies both to the store download size (APK/AAB) and to the size on the
  user's device after install.** Both ways of growing it are rejected by the
  owner: bundling the 65 MB glyph-identical page fonts, and downloading packs
  on demand (the complete Quran must be bundled and present offline, with no
  download packs).

## Open decisions (owner to choose)

- Layout-identical mushaf rendering with one bundled font is **confirmed**
  (2026-12-20): same 604 pages, same words per line/page, tajweed colors,
  banners, at ~4–5 MB bundled total (assets ~4.11 MB + code/deps est.), glyph shapes from the single font.
- Tasmee engine stage (offline model licensing review + native size spike first).
