# Spec: Names of Allah (أسماء الله الحسنى)

> **Status:** Production (confirmed 2026-12-28; closed 2027-01-02)
> **Created:** 2026-12-19
> **Note:** The developer confirmed the running app on a real device (2026-12-19), confirmed production status on 2026-12-28, and completed full line-by-line review, automated device testing, and fresh screenshot capture on 2027-01-02.

## Goal
Provide an offline, authentic Arabic experience for browsing, searching, and reflecting on the 99 Names of Allah (أسماء الله الحسنى) with their meanings, Quranic verses, Hadith evidence, and scholarly explanations.

**Domain layer for this feature:** none (read-only bundled JSON data mapped directly by the repository; no complex business rules).

---

## Part 1: Home entry & 99 Names grid

### Home entry
- [x] On the Home screen, the user sees a Names of Allah entry card alongside the Qibla card. **Amended 2027-01-02 (developer):** simplified to a cardless icon (`AppSpacing.icon32`) with the title directly below it.
- [x] Tapping the Names of Allah entry card navigates to the Names of Allah grid screen.

### Names grid & search
- [x] On opening the Names of Allah screen, the user sees a unified app bar matching the shared app-bar style and a search field. **Amended 2026-12-20 (developer):** the search field lives in the app bar behind a search icon; back inside search returns to the normal bar instead of leaving the screen.
- [x] While the bundled data is loading, the user sees a loading skeleton.
- [x] If loading the bundled data fails, the user sees an error message with a Retry button.
- [x] Once loaded, the user sees all 99 Names of Allah in a grid layout where each card displays the name number (1–99), the diacritized Arabic name, and its short meaning. **Amended 2026-12-20 (developer):** the name is start-aligned and the number is a large faint watermark in the card's bottom corner instead of a badge beside the name; the loading skeleton still bones the real card. **Amended 2026-12-29 (developer):** the whole grid sits inside a single full-height `AppCard` (like the Adhkar home section card) instead of scrolling directly on the screen; screen padding wraps the card and the grid scrolls inside it, clipping at the card border.
- [x] Long text inside a grid card scrolls inside the card (matching the Home Adhkar card behavior) without overflowing or moving the card itself.
- [x] Typing in the search field filters the grid instantly by Arabic name (ignoring diacritics) or short meaning.
- [x] The search field accepts Arabic letters (and spaces) only, rejecting digits, English letters, and symbols via the shared validator/input rules.
- [x] When a search query matches no names, the user sees an empty-search state with a button to clear the search query.

---

## Part 2: Name details & navigation

**Amended 2026-12-29 (developer):** this whole part is superseded — the detail screen, its route, and the previous/next + related-name navigation are deleted. Tapping a name in the grid opens `NameDetailSheet`, a bottom sheet holding all of that name's data (meaning, explanation, Quran/Hadith evidence, scholarly statements, related names for display) in organized sections, over the untouched grid.

### Detail screen content
- [x] Tapping any name card opens the dedicated Name Detail screen with the unified app bar showing the selected name. **Superseded 2026-12-29:** opens the details sheet instead (see amendment above).
- [x] On the Name Detail screen, the user sees the diacritized Arabic name, its number, its short meaning, and the full explanation.
- [x] When Quranic evidence is present for the name, the user sees each verse rendered in the Quranic font (`AmiriQuran`) along with its surah and verse number. **Amended 2027-01-02:** structured verses render with `QuranSurahBanner` in the Uthmanic Hafs font (`fontQuranReadingW400Primary`) so Arabic-Indic digits appear inside the ornate ayah-end marker.
- [x] When Hadith evidence is present for the name, the user sees each hadith and its source/takhrij; when absent, the section is hidden.
- [x] When scholarly statements are present for the name, the user sees them in a dedicated section; when absent, the section is hidden.
- [x] When related names are present, the user sees them as tappable chips; tapping a related name navigates to that name's detail view. **Superseded 2026-12-29:** chips are display-only in the sheet.
- [x] Book metadata (book title, chapter, page number, and Shamela URL) is never displayed anywhere in the UI.

### Sequential navigation
- [x] On the Name Detail screen, the user sees Previous and Next controls to move sequentially between names (1 through 99) without returning to the grid. **Amended 2026-12-28 (developer):** the controls are inside the top name card, around the selected name in the center and each label previewing the name it opens; the separate bar above the card and the numeric ID before the name were removed. **Superseded 2026-12-29:** previous/next controls deleted with the detail screen.
- [x] On the first name (1), the Previous control is disabled; on the last name (99), the Next control is disabled. **Superseded 2026-12-29:** no previous/next controls remain to disable.

---

## Part 3: Shared / Cross-cutting
- [x] Shared unified AppBar component in `core/` is created and adopted across Names of Allah views and all existing feature views that currently build their own AppBar.
- [x] Redundant in-app copy confirmation toast in the Adhkar reader screen is removed (relying on the OS clipboard feedback).

---

## Part 4: Quality assurance
- [x] Cubits, repositories, and validators are covered by unit tests.
- [x] Every view state (loading, empty search, error, content) has a widget test, including the no-needless-scroll check.
- [x] Integration tests cover the key flows (Home -> Names grid -> Search -> Details sheet). **Amended 2026-12-29 (developer):** the prev/next and related-navigation steps were replaced by opening and closing the sheet.
- [x] Verified across supported screen sizes, orientations, dark/light themes, RTL layout, and text scale up to 2.0.
- [x] Verified animation and motion, including transitions and gestures.
- [x] Screenshots captured for every view and state in light and dark themes, stored under `screenshots/asma/`. **Completed 2027-01-02:** 12 fresh PNG captures (`01`–`06` light & dark), obsolete `.jpg` captures deleted, and `asma-preview.png` / `asma-showcase.png` regenerated.
- [x] Feature README and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer; not part of this spec.
- Favorites / Bookmarking (`C-05`) — developer does not want favorites.
- Audio pronunciation per name (`C-06`) — developer excluded audio.
- Memorization quiz / flashcards (`C-07`) — developer excluded quiz/flashcards.
- Built-in Tasbih counter per name (`C-08`) — belongs to the dedicated `Tasbih` feature.
- Daily Name notification / home-screen widget (`C-09`) — developer excluded notifications and widget.
- Displaying book reference (`book_reference`: book title, page number, Shamela URL) or `sources` metadata in the UI.
- Copy action (`C-04`) — developer removed copy from Names of Allah.

## Content verification
- The developer verified the bundled JSON content on 2026-12-19.
