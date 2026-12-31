# Spec: Adhkar — Azkary content and home navigation

> **Status:** In progress
> **Created:** 2026-12-30
> **Note:** Follow-up change to `spec.md` for the Adhkar feature. Derived from the developer's decisions on 2026-12-30 (see `discovery.md`, round 2026-12-30). Where this spec conflicts with `spec.md`, this spec supersedes it. All requirements start unchecked. Gate 1 approved by the developer on 2026-12-30 (Goal, Out of Scope, and the Open Questions assumptions confirmed; phase split A1-A3 approved the same day).

## Goal
Replace the bundled adhkar content with the approved Azkary library (11 groups, 133 categories, 274 adhkar, 3 collections, and Quranic duas) and change the Adhkar tab to quick shortcuts plus section cards that open bottom sheets, so users reach any dhikr in fewer taps while keeping the current reader, counters, pinning, custom azkar, and reminders.

**Domain layer for this feature:** yes (bundled content, ids, and category grouping change)

---

## Part 1: Home — quick shortcuts and section cards

### Quick shortcuts
- [x] The Adhkar home shows a quick-shortcuts area above the section cards.
- [x] On first run (no saved pin list), the shortcuts are, in this order: أذكار الصباح, أذكار المساء, أذكار الاستيقاظ من النوم, دعاء الاستفتاح, أذكار النوم, الأذكار بعد السلام من الصلاة, جوامع الدعاء.
- [x] At the end of the shortcuts area there is an "إضافة ذكر" action with an icon and text, like the current add action; tapping it opens the existing create custom category flow.
- [x] Tapping a category shortcut opens its reader directly; tapping a collection shortcut opens that collection's sheet.
- [x] Pinned items appear in the shortcuts area in pin order; unpinned items do not appear there.
- [x] The pin/unpin action is available for every category and collection, from the actions sheet and the reader menu.

### Section cards
- [x] Below the shortcuts the home shows five section cards in this order: حصن المسلم, الرقية الشرعية, أدعية جامعة, أدعية الأهل, الأدعية القرآنية.
- [x] Tapping حصن المسلم opens the حصن المسلم sheet (Part 2).
- [x] Tapping any of the other four cards opens its sheet (Part 3).
- [x] User-created custom categories appear on the home as cards and open their reader directly. (Open Question 1)
- [x] The existing section header and options menu stay.
- [x] Loading shows a skeleton; a failed load shows an error with retry.

---

## Part 2: حصن المسلم sheet

- [x] The sheet lists the 11 groups in bundled order: اليوم والليلة, النوم, الطهارة والصلاة, الهم والكرب والاستعاذة, المرض والجنائز, السفر, الطعام والصيام, الحج والعمرة, المطر والريح والهلال, الأهل والناس, الاستغفار والتسبيح.
- [x] Groups appear as a toggle list: tapping a group expands or collapses its categories.
- [x] Each expanded group shows its categories in bundled order; tapping a category opens its reader.
- [x] The sheet title and close action are visible, and the sheet scrolls when its content is long.

---

## Part 3: Collection and Quranic-duas sheets

- [x] الرقية الشرعية sheet lists its 2 categories (الرقية الشرعية من القرآن الكريم, الرقية الشرعية من السنة النبوية); tapping one opens its reader.
- [x] أدعية جامعة sheet lists its 2 categories (جوامع الدعاء, أدعية الأنبياء); tapping one opens its reader.
- [x] أدعية الأهل sheet lists its 5 categories; tapping one opens its reader.
- [x] الأدعية القرآنية sheet lists the 29 surahs; tapping a surah opens its reader with all duas of that surah. (Open Question 2)
- [x] Each sheet opens with a loading skeleton and shows an error with retry when its content fails to load; the home cards stay usable.

---

## Part 4: Reading and content

- [x] The reader works the same for all bundled reader categories: 133 حصن المسلم categories, 9 collection categories, and 29 Quranic-duas surahs; each opens as the existing card list with counters, copy, menu, settings, exit confirmation, completion dialog, and session-only counters.
- [x] Each item's repetition target comes from the source `repeat`; Quranic duas count once.
- [x] Quran text is shown in Uthmani script: an item with Uthmani text renders it in the Quran reading style instead of the normal text; an item marked Quran in the source but without Uthmani text renders as normal dhikr text.
- [x] Quranic duas show the surah name header above the dua and keep the ayah numbers inside the text as stored.
- [x] Prefixes (istiadha/basmala) appear on their own line above the Quran text, as now.
- [x] The bundled content uses the approved Azkary data: 274 adhkar, 106 collection adhkar, and 56 Quranic duas. `source`, `virtue`, and `grading` are not included; `corrected` is merged into the dua text; tib content is not included.
- [x] Bundled category and item ids are the Azkary string ids (`hisn-001`, `cat-001`, `ruqyah-01`, and so on).
- [x] The old built-in content (5 categories, 83 items) is replaced; no old built-in category, item, or comparison remains.

---

## Part 5: Pin, custom azkar, reminders, and stored data

- [x] Pin state persists across restarts; a pin for an item that no longer exists is dropped on load.
- [x] Custom categories and their items stay usable, persist, and open in the reader.
- [x] Built-in edit and restore work for the new categories and item ids; saved edits that refer to removed old built-in categories or items are ignored and dropped.
- [x] Reminders work for any new category (at most five categories in total, one schedule per category); reminders attached to removed old built-in categories are dropped on load.
- [x] Copying an item includes the category title and the item text; there is no virtue line because virtue is removed.
- [x] Everything works offline; no new packages or permissions are added.

---

## Part 6: Quality assurance

- [x] Cubits, repositories, and validators touched by this change are covered by targeted unit/widget tests.
- [ ] Every view state (loading, empty, error, content) has a widget test (reader/category editor covered; home section states need stronger coverage).
- [ ] Integration tests cover the key flows: open each sheet, open a category reader, pin and unpin a shortcut, add a custom category, and add a reminder to a new category.
- [ ] Verified across supported screen sizes, orientations, and text scale, including sheets.
- [ ] Verified animation and motion, including sheet and toggle transitions.
- [ ] Screenshots captured for every view and state, stored under `screenshots/adhkar/`.
- [ ] Feature README and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer on 2026-12-30; not part of this change.
- Tib (الطب النبوي) content and screen — the asset was deleted and is not part of the app.
- `source` (references) — not displayed and removed from the data.
- `virtue` (فضل الذكر) — not displayed and removed from the data.
- Splitting the adhkar and categories files further or lazy-loading the main adhkar content — the data is small; no need.
- Comparing the new content with the old 5 categories — the old content is not kept.
- A favorites feature beyond pinning.
- Migrating old pins, reminders, or built-in edits to the new content.

## Open Questions
- **Custom categories on the new home:** where do user-created custom categories appear? Assumption: as cards with the section cards; tapping one opens the reader directly. **Confirmed by the developer on 2026-12-30.**
- **Quranic duas layout:** the sheet lists the 29 surahs, and tapping a surah opens one reader with all its duas under the surah name header. Is that the intended grouping, or should the sheet list the 56 duas directly? **Confirmed (surah grouping) by the developer on 2026-12-30.**
- **Default shortcuts persistence:** the 7 default shortcuts show until the user pins or unpins anything; after that, the saved pin list replaces the defaults. Is that acceptable? **Confirmed by the developer on 2026-12-30.**
- **Built-in edit and restore scope:** existing edit and restore apply to all bundled reader categories (133 + 9 + 29) with the new string ids; old saved edits are ignored. Confirm. **Confirmed by the developer on 2026-12-30.**
