# Spec: Names of Allah (أسماء الله الحسنى)

> **Status:** Done, awaiting production confirmation
> **Created:** 2026-12-19
> **Note:** All requirements start unchecked (`[ ]`) and are compared against the code later. The developer confirmed the running app on a real device (2026-12-19) and deferred only the screenshots (same as Adhkar and Qibla).

## Goal
Provide an offline, authentic Arabic experience for browsing, searching, and reflecting on the 99 Names of Allah (أسماء الله الحسنى) with their meanings, Quranic verses, Hadith evidence, and scholarly explanations.

**Domain layer for this feature:** none (read-only bundled JSON data mapped directly by the repository; no complex business rules).

---

## Part 1: Home entry & 99 Names grid

### Home entry
- [x] On the Home screen, the user sees a Names of Allah entry card alongside the Qibla card.
- [x] Tapping the Names of Allah entry card navigates to the Names of Allah grid screen.

### Names grid & search
- [x] On opening the Names of Allah screen, the user sees a unified app bar matching the shared app-bar style and a search field. **Amended 2026-12-20 (developer):** the search field lives in the app bar behind a search icon; back inside search returns to the normal bar instead of leaving the screen.
- [x] While the bundled data is loading, the user sees a loading skeleton.
- [x] If loading the bundled data fails, the user sees an error message with a Retry button.
- [x] Once loaded, the user sees all 99 Names of Allah in a grid layout where each card displays the name number (1–99), the diacritized Arabic name, and its short meaning. **Amended 2026-12-20 (developer):** the name is start-aligned and the number is a large faint watermark in the card's bottom corner instead of a badge beside the name; the loading skeleton still bones the real card.
- [x] Long text inside a grid card scrolls inside the card (matching the Home Adhkar card behavior) without overflowing or moving the card itself.
- [x] Typing in the search field filters the grid instantly by Arabic name (ignoring diacritics) or short meaning.
- [x] The search field accepts Arabic letters (and spaces) only, rejecting digits, English letters, and symbols via the shared validator/input rules.
- [x] When a search query matches no names, the user sees an empty-search state with a button to clear the search query.

---

## Part 2: Name details & navigation

### Detail screen content
- [x] Tapping any name card opens the dedicated Name Detail screen with the unified app bar showing the selected name.
- [x] On the Name Detail screen, the user sees the diacritized Arabic name, its number, its short meaning, and the full explanation.
- [x] When Quranic evidence is present for the name, the user sees each verse rendered in the Quranic font (`AmiriQuran`) along with its surah and verse number.
- [x] When Hadith evidence is present for the name, the user sees each hadith and its source/takhrij; when absent, the section is hidden.
- [x] When scholarly statements are present for the name, the user sees them in a dedicated section; when absent, the section is hidden.
- [x] When related names are present, the user sees them as tappable chips; tapping a related name navigates to that name's detail view.
- [x] Book metadata (book title, chapter, page number, and Shamela URL) is never displayed anywhere in the UI.

### Sequential navigation
- [x] At the bottom of the Name Detail screen, the user sees Previous and Next controls to move sequentially between names (1 through 99) without returning to the grid. **Amended 2026-12-20 (developer):** the controls moved directly under the app bar as the shared text prev/next bar (already used by Adhkar and Tasbih), each label previewing the name it opens; the bottom bar was removed.
- [x] On the first name (1), the Previous control is disabled; on the last name (99), the Next control is disabled.

---

## Part 3: Shared / Cross-cutting
- [x] Shared unified AppBar component in `core/` is created and adopted across Names of Allah views and all existing feature views that currently build their own AppBar.
- [x] Redundant in-app copy confirmation toast in the Adhkar reader screen is removed (relying on the OS clipboard feedback).

---

## Part 4: Quality assurance
- [x] Cubits, repositories, and validators are covered by unit tests.
- [x] Every view state (loading, empty search, error, content) has a widget test, including the no-needless-scroll check.
- [x] Integration tests cover the key flows (Home -> Names grid -> Search -> Detail -> Prev/Next -> Related name).
- [x] Verified across supported screen sizes, orientations, dark/light themes, RTL layout, and text scale up to 2.0.
- [x] Verified animation and motion, including transitions and gestures.
- [ ] Screenshots captured for every view and state, stored under `screenshots/names_of_allah/`.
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
- Displaying book reference (`book_reference`: book title, page number, Shamela URL) or `sources` metadata in the UI (stripped from bundled JSON as well).

## Open Questions
- **Content verification:** The bundled JSON (derived from `rn0x/Names_Of_Allah_Json`, MIT, Dr. Saeed Al-Qahtani) was verified by the developer on 2026-12-19.
