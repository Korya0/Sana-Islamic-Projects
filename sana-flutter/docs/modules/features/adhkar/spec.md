# Spec: Adhkar

> **Status:** In progress
> **Created:** 2026-12-16
> **Note:** Derived in requirements Light mode from the old app's azkar spec (148 requirements across reading, tasbeeh, custom azkar, reminders, and shared behavior) plus developer decisions recorded in `discovery.md` on 2026-12-16. All requirements start unchecked. Gate 1 approved by the developer on 2026-12-16 (Goal and Out of Scope confirmed; verifier: محمود محمد). Status becomes In progress when implementation starts.
>
> **2026-12-30:** A content and home-navigation change is specified in `spec-azkary.md` (Azkary content, quick shortcuts, section cards, bottom sheets, string ids, Uthmani text). Where it conflicts with Parts 1, 3, 4, and 7 here, `spec-azkary.md` supersedes this spec. The bundled text presentation rules in Part 7 (line-break/tashkeel passes) no longer apply to the replaced content.

## Goal
Let users browse and read azkar with a simple counter, create and manage their own azkar categories, and count tasbeeh freely, all locally and without an account — with bundled per-item audio for the morning/evening and after-prayer categories.

**Domain layer for this feature:** yes (proposed; reading, custom azkar, tasbeeh, and reminders each persist or resolve content independently)

---

## Part 1: Reading — home, reader, copying, and font size

> Part 1 approved by the developer on 2026-12-16 (Gate 1, partial — remaining Parts pending presentation).

### Home

- [x] The home screen shows azkar categories in a responsive grid, each with an icon and a name.
- [ ] Category cards use a plain icon above a centered two-line title, and the grid fades in over 200 ms (skipped under reduce motion); loading uses a skeleton.
- [ ] The home screen has no app bar; the azkar section header carries the options action, and the options sheet is the entry to custom-azkar management and the shared reading settings. **Amended 2026-12-20 (developer feedback, `refactor` branch):** the header three-dot opens an options bottom sheet styled like the reader menu (settings, add category) instead of opening the settings sheet directly.
- [ ] Custom azkar categories appear before built-in categories in the grid.
- [ ] Creating a custom azkar category is done from the custom azkar management screen, including its empty state and its in-list create action when items exist.
- [ ] A dedicated screen lists saved custom or modified azkar categories, shows an empty state when there are none, and provides add/edit entry points.
- [x] Long-pressing a category opens its actions (edit, restore original built-in content when applicable, delete when applicable), with icons beside the restore and delete actions.
- [x] The user can pin a built-in or custom category to a favorites section at the start of the home grid and unpin it later; unpinned categories keep their stable order.

### Reading screen

- [x] Choosing a category opens the reading screen with one focused zikr card at a time; the screen itself never scrolls, while long zikr content scrolls inside its card.
- [ ] **Amended 2026-12-21 (developer):** choosing a category opens the reading screen as one scrolling list of every zikr card; there is no previous/next header, and each card carries its own counter and actions.
- [x] An animated dotted strip above the card fills by completed azkar, and a centered label states how many azkar have been read out of the total. **Amended 2026-12-20 (developer):** the dotted strip was removed (plain label like the tasbeeh screen) and the previous/next labels preview the first words of the dhikr they open. **Amended 2026-12-21 (developer):** the plain progress label is removed too; the list and the per-card completion state carry the progress.
- [x] Previous/next controls navigate between azkar; completing a repetition cross-fades to the first incomplete zikr card, and reaching the end returns to the first incomplete zikr when any remain.
- [ ] **Amended 2026-12-21 (developer):** completing a zikr scrolls the list directly to the next incomplete zikr so the user never has to find it.
- [ ] **Amended 2026-12-19 (tasbih spec Part 1):** when the user goes back to a zikr whose target is already complete and taps its counter, the count keeps increasing above the target instead of being blocked; the automatic move to the next incomplete zikr on completion stays.
- [ ] Each card centers the zikr text, separates any virtue section with a divider, aligns virtue text to the reading direction, and keeps copy in a compact outlined chip at the card's top side. **Amended 2026-12-21 (developer):** the copy, reset, counter, and audio controls sit together in the card's counter footer; the text and virtue stay centered/start-aligned as before. **Amended 2026-12-28 (developer):** the counter and decrement stay visible; reset, copy, and available audio actions open from a vertical three-dot bottom sheet.
- [ ] ~~The circular counter and the decrement/reset controls sit together in one outlined pill beside the inline counting hint; copy, reset, and counter controls are equally sized where they appear together.~~ **Amended 2026-12-28 (developer):** the counter and minus control remain visible in the card footer; reset and the card's other available actions appear in the three-dot bottom sheet.
- [x] Reading counters are kept only for the current session and are not saved between app restarts.
- [ ] One three-dot action opens a sheet with the shared inline settings plus contextual actions for the current category (edit, restore original built-in content, delete a custom category), with icons beside restore and delete.
- [x] Trying to exit reading with started but incomplete progress shows an exit confirmation; without started incomplete progress, exit proceeds without confirmation.
- [x] When all azkar in the reading session are completed by normal progress, the app shows completion feedback and closes the reading screen automatically; edits that make the session appear complete do not trigger this.
- [x] The user can copy an azkar item as formatted text including the category title, the zikr text, and the labeled virtue section when a virtue is present.

### Font size settings

- [x] The shared settings section shows the font-size controls with a live text preview directly below the haptic and volume-button counting controls.
- [x] The chosen font size applies to azkar texts and is restored when the app is reopened.

---

## Part 2: Tasbeeh

> Part 2 approved by the developer on 2026-12-16 (Gate 1, partial — remaining Parts pending presentation).

### Home card and screen

- [ ] A full-width tasbeeh card appears above the azkar categories on the home screen.
- [ ] When no tasbeeh items are saved, the home card and the tasbeeh screen share the same initial card: title "السبحة", hint "اختر ذكر" (**removed 2026-12-20, developer: the chips follow the title directly**), three preset chips ~~(سبحان الله، أستغفر الله، الحمد لله — each with 33 beneath it)~~ → **amended 2026-12-19 (tasbih spec Part 4):** chips show the name only with no 33 beneath: «اللهم صلِّ على محمد»، «أستغفر الله»، «الحمد لله», and each preset is created free (no target); plus an "إنشاء سبحة" header action that opens the custom-tasbeeh form. **Amended 2026-12-20 (developer feedback, `refactor` branch):** the home header action is now a three-dot icon opening the tasbeeh options sheet (reminder, settings, list, create) shared with the tasbeeh screen; create opens from that sheet. **Amended 2026-12-29 (developer):** the preset chips are followed by a visible "إنشاء سبحة" button on both home and the tasbeeh screen.
- [ ] While saved items are loading, the tasbeeh screen does not briefly flash the empty preset state; the loaded state is shown once loading completes.
- [ ] The saved-tasbeeh home card shows the zikr on up to two lines with a 33-dot ring gauge and the count inside it, plus one "متابعة التسبيح" action; the card shows no remaining-count line.
- [ ] The tasbeeh screen reuses the reading-card layout, does not scroll itself (long text scrolls inside the card), and its app-bar three-dot action opens the shared inline settings (font size, haptics, volume-button counting). **Amended 2026-12-21 (developer):** the tasbeeh screen becomes a scrolling list exactly like the reader (one card per saved tasbeeh item, each with its own counter and actions); the tasbeeh statistics card stays above the list. **Amended 2026-12-29 (developer):** hide the stats card when today's count, best day, and streak are all zero.
- [ ] Below the app bar, the "قائمة السبح" action opens a sheet listing saved tasbeeh items, and "إنشاء سبحة" opens the create form. **Amended 2026-12-21 (developer):** the saved items are the screen's own list; both actions stay in the options menu (the sheet also serves the home card).

### Counter behavior

- [ ] Tapping the circular counter increases the count; the circular counter displays the remaining count when a target exists and shows completion at the target. **Amended 2026-12-20 (developer):** accepted counts keep a minimum gap (anti-spam); a settings switch scales the gap by the dhikr's Arabic letters with a max and min.
- [ ] After reaching a target, the next tap starts a new counting cycle at one.
- [ ] The user can count freely without a target; free counting stops at ~~9999~~ **999,999,999** and target counts accept at most ~~four~~ **nine** digits (**amended 2026-12-19, tasbih spec Part 1**).
- [ ] The counter, decrement (minus one), and full reset controls appear together in one outlined pill beside the counting hint; decrement ~~and reset~~ needs no confirmation and opens no menu or dialog **— amended 2026-12-19 (tasbih spec Part 3): reset now asks for confirmation in both the adhkar reading counter and the tasbeeh counter; decrement stays immediate**. **Amended 2026-12-28 (developer):** the counter and decrement remain visible; reset opens from the card's vertical three-dot bottom sheet and still asks for confirmation.
- [ ] The zikr text and counter are centered together in the reading area, long text scrolls within that area, and edit/delete appear as icon-only actions inside the card. **Amended 2026-12-21 (developer):** every saved tasbeeh is its own card in the scrolling list, each with its own counter, reset, edit, and delete; the text grows with the list instead of scrolling inside the card. **Amended 2026-12-28 (developer):** each card's three-dot bottom sheet contains reset, edit, and delete; the counter and decrement remain visible.
- [ ] Each tasbeeh item keeps its own independent counter, and counts and targets are still there after closing and reopening the app.
- [ ] In free mode the home gauge display wraps to zero at 1000 while the ring follows the wrapped value.

### Managing tasbeeh items

- [ ] The user can create a custom tasbeeh item (text field labeled "نص السبحة", at most 500 characters, repeated whitespace collapsed to single spaces), edit it including its target, and delete it after a confirmation message.
- [ ] The tasbeeh item sheet allows editing or deleting a shown saved item, and selecting an item switches the counter in place. **Amended 2026-12-21 (developer):** tapping a card counts it and makes it the selected item (the one the volume buttons and the home card follow); the sheet stays as a management shortcut. **Amended 2026-12-28 (developer):** each saved item shows a vertical three-dot action; tapping it opens a bottom sheet with edit and delete.
- [ ] Tasbeeh wording uses "سبحة/سبح" everywhere ("قائمة السبح", "إنشاء سبحة").

---

## Part 3: Custom azkar

> Part 3 approved by the developer on 2026-12-16 (Gate 1, partial — remaining Parts pending presentation).

- [x] The user can create a custom azkar category with a name and one or more azkar items, each with text and a target count; required fields are validated before saving.
- [x] Adding or editing a zikr opens a dedicated full-screen form (text, optional virtue, target count) and returns to the category editor without losing its draft. **Amended 2026-12-20 (developer):** the form is now a bottom sheet (like the tasbeeh form), the virtue field was removed (an existing virtue is kept), and an empty target counts freely up to the shared cap.
- [x] The user can add, edit, and remove azkar items within a custom or edited category before saving, subject to the category's editing constraints, and can reorder items by dragging from the edit screen. **Amended 2026-12-28 (developer):** bundled items that allow edit only show a direct edit action; items that allow both edit and remove show a vertical three-dot menu with both actions.
- [x] A saved custom azkar category appears in the azkar categories and is still there after closing and reopening the app.
- [x] The user can edit a custom azkar category, including its name, its azkar items, and each item's target count.
- [x] The user can edit a built-in category's content: the built-in name stays unchanged, original non-removable items can have their target count edited but cannot be removed, and user-added items can be edited or removed.
- [x] Saving edits while reading applies the updated content to the current reading session and preserves per-item counter progress, clamped to the updated targets.
- [x] The user can delete a custom azkar category after a confirmation message, and restore a modified built-in category to its original bundled content after a confirmation message.
- [x] Closing a create or edit form or sheet with unsaved changes shows a confirmation to discard changes.
- [x] The category name field is labeled "اسم قسم الأذكار", the create action is a text+icon button in the body header beside the name field in one row (no floating button), required fields show a red `*` mark, and optional fields show "(اختياري)".
- [x] The zikr text field keeps a fixed height and scrolls inside its box; no text field anywhere grows to fit its text.
- [x] The custom/modified azkar list avoids a loading skeleton for very fast loads to reduce visual flicker.

---

## Part 4: Reminders

> Part 4 approved by the developer on 2026-12-16 with amendments (Gate 1, partial): any category is reminder-eligible (max five categories), and battery-optimization guidance appears in the same notification-permission state, not as a later step.

- [x] The user can add a reminder to any azkar category, custom or built-in; no category is excluded from reminders. **Amended 2026-12-29:** morning and evening are now separate categories, so each one carries its own single schedule.
- [x] The user can set the reminder time and choose which days it repeats (Saturday to Friday; all seven selected repeats every day), and can edit or remove an existing reminder.
- [x] At most five categories in total can have reminders, chosen freely by the user, whether custom or built-in; each category has at most one reminder schedule. **Amended 2026-12-29:** the combined-category exception is gone with the morning/evening split.
- [x] An existing reminder can be removed from the permission or denied sheet even while notification permission is denied.
- [x] Deleting an azkar category cancels all reminders attached to it; restoring a built-in category keeps its reminder because the category still exists after the restore.
- [x] Saving a reminder stores it before scheduling its notification; a scheduling failure leaves no reminder without a schedule and no orphan notification (the previous reminder is restored, or the new one is dropped and cancelled).
- [x] Deleting a reminder removes its record before cancelling its notification, and a failed delete leaves the notification schedule untouched.
- [x] The reminder form sheet has one row with three sections (centered unboxed clock icon; start-aligned column with the time label and selected time; the time picker action), weekday chips in four-plus-three rows ordered Saturday-first, all weekdays selected by default for a new reminder (editing preserves the saved selection), and Save in the sheet header enabled only when the schedule is valid and changed from the loaded values.
- [x] Permission, denied, and error content appears directly on the reminder sheet beneath its header, without an extra card, and the sheet keeps its title and close/back header visible in those states.
- [x] The app asks for notification and exact-alarm permissions through one shared permission flow; battery-optimization guidance (when the app is not exempt) and exact-alarm guidance (when exact alarms are unavailable on Android) appear within the same notification-permission state/surface (for example, in the reminder sheet alongside the permission state), not as a separate later step, each action requests the permission and rechecks, and a failure while checking or requesting those permissions is shown to the user instead of being ignored.
- [x] Reminder scheduling and presentation follow the app-wide shared notification rules (to be specified for this app — see Open Questions); azkar does not define its own permission, scheduling, or presentation rules, and the five-category azkar budget stays in this spec.

---

## Part 5: Shared behavior

> Part 5 approved by the developer on 2026-12-16 (Gate 1, partial — remaining Parts pending presentation).

### Haptics and volume-button counting

- [x] Each tap on a counter gives light haptic feedback, completing an item gives a distinct haptic feedback, and the user can turn haptic feedback off.
- [x] Counting with the hardware volume buttons is available on Android, off by default, and an explicit opt-in is kept across restarts; the setting is visible on every platform but disabled with an explanation off Android.
- [x] While a counter screen (reading or tasbeeh) is open in the foreground and the setting is on, volume up adds one count (first incomplete zikr in the reader, selected item in tasbeeh) and volume down subtracts one, never below zero; holding a button counts once per press and the device volume does not change.
- [x] When the setting is off, another screen or sheet covers the counter, or the app is not in the foreground, the volume buttons behave normally.

### Validation and forms

- [ ] Every text field requires at least three Arabic letters; one-character and punctuation-only values are rejected.
- [ ] Duplicate category names and duplicate tasbeeh texts are rejected.
- [ ] Counts are capped at ~~9999~~ **999,999,999 (9 digits)** in form fields, counters, and stored data (**amended 2026-12-19, tasbih spec Part 1**).
- [ ] Every bottom sheet shows its title at the start of the header beside a close (or back, when opened from another sheet) icon; form sheets show a text Save action at the end of the header, have no Save/Cancel buttons at the bottom, keep Save disabled until the fields are valid, and ask before discarding unsaved changes on close.

### Feedback and data consistency

- [ ] Full-page and list loading uses skeletons (no spinners); success feedback appears only for one-shot mutations whose result is not otherwise visible, every failed user-initiated operation shows an error, and a failed counter increment reverts silently.
- [ ] After actions that change azkar or tasbeeh data, returning to a list or screen shows the latest saved state, and saved data remains usable after app restart, including quick or repeated saves.
- [ ] If stored user data is unreadable or partly corrupted, the app falls back to a usable empty state without silently destroying the unreadable payload.

---

## Part 6: Audio playback — removed 2026-12-29

> **Removed at the developer's request on 2026-12-29.** The bundled recordings, the `just_audio` dependency, and every playback path (service, cubit, controls, tests) were deleted; adhkar is text and counters only. The requirements below are kept as history and no longer apply.

> Part 6 approved by the developer on 2026-12-16 with amendment (Gate 1, partial): audio auto-continues to the next item on completion; manual card navigation stops playback just like leaving the screen.

- [x] In the bundled morning/evening and after-prayer categories, each zikr item with audio shows a play/pause control that plays that item's own bundled recording; playback needs no network.
- [x] Categories without audio (sleep, waking up, mosque, clothes, prayer supplications) show no audio control and work exactly as before.
- [x] When an item's audio finishes, playback automatically continues with the next item's audio (where present) in the same category; manually navigating to another card (previous/next) stops playback, as does leaving the reading screen. **Amended 2026-12-21 (developer):** auto-continue stays, but starting playback on another card stops the previous playlist and starts from that card; the card whose audio is actually playing shows the pause control, and playback continues until stopped or another card starts.
- [x] Audio playback is independent of counting: counting, decrement, reset, and completion work the same with or without audio playing.

---

## Part 7: Bundled text presentation

> Part 7 approved by the developer on 2026-12-16 with amendment (Gate 1, partial): when both istia'dha and basmala precede a verse, each gets its own line; presentation rules live in the bundled JSON data, not in code.

- [x] In bundled texts, a full basmala or full istia'dha that precedes a verse is displayed on its own line, separated from the verse that follows; when both precede a verse, each is on its own line (istia'dha line, basmala line, then the verse).
- [x] Non-Quranic bundled dhikr texts and their descriptions are shown without tashkeel; Quranic texts keep their full tashkeel.
- [x] Bundled content ships with the app and updates only through app releases; there are no accounts, sync, or remote content updates in this feature.
- [x] These line-break and tashkeel rules are properties of the bundled JSON data itself; the app renders the stored text unchanged and applies no runtime line-splitting or tashkeel stripping in code.

---

## Part 8: Quality assurance

> Part 8 approved by the developer on 2026-12-16 (Gate 1, partial): its screenshots and feature-README/docs review are the pre-merge closing stage. All eight Parts are approved and Gate 1 was passed in full on 2026-12-16 (Goal, Out of Scope, phase order, and verifier confirmed; see Open Questions for the two items deferred to the coding gate).

- [x] Cubits, repositories, use cases, and validators are covered by unit tests; every view state (loading, empty, error, offline, content) has a widget test.
- [x] Integration tests cover the key flows: create custom category and read to completion, edit built-in and restore, tasbeeh preset add/count/persist, shared settings persistence across restart, reminder create/edit/delete including denied-permission and five-category limit, exit confirmation with preserved progress, and audio play/stop per item offline.
- [x] Verified across supported screen sizes, orientations, and text scale, including dialogs and sheets; verified animation and motion, including transitions and reduce-motion behavior.
- [ ] Screenshots captured for every view and state, stored under `screenshots/adhkar/`.
- [x] Bundled-text diff check: after the text passes, kept Quranic texts are byte-identical to their sources and every other change is only the specified presentation edits; the named human verifier has approved all bundled religious texts.
- [x] Feature README and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer (Gate 1, 2026-12-16); not part of this spec for now. Later items point to `docs/backlog.md`:

- AI-generated azkar (no plan for it).
- Saving daily reading progress between sessions (reader counters stay session-only).
- Time-based category reordering on the home screen (stable places; highlighting without reordering is specified in Part 1).
- ~~Statistics and streaks.~~ → **Reopened 2026-12-19 for Tasbih only** (daily goal, today/best-day/streak — see `modules/features/tasbih/spec.md` Part 2 and `docs/backlog.md`); adhkar reading itself still has no such statistics.
- Search across categories at this stage (favorites pinning is specified in Part 1; search itself is Later in the backlog).
- Backup/export of custom azkar.
- Sharing azkar as an image, link, or importable format.
- Keeping the screen on.
- Cloud sync and accounts; remote/self-hosted audio or content delivery for this feature (audio is bundled).
- Volume-button counting in the background or while the screen is locked, and on non-Android platforms.
- Categories and audio tracks from the evaluated source that the developer did not select (including the adhan category and all full-category audio tracks).
- Search across category titles (Later — see `docs/backlog.md`).
- Android home-screen widget (Later — see `docs/backlog.md`).

## Open Questions
- **Implementation phase order (decided 2026-12-16):** reading + shared settings (with audio), then tasbeeh, then custom azkar, then reminders, then favorites pinning. This order guides the plan; it is not a requirement change.
- **Named verifier (decided 2026-12-16):** محمود محمد verifies the bundled religious texts (and the text-transformation diff) before production.
- **Morning/evening reminder budget (decided 2026-12-16):** the combined morning/evening category carries two separate reminder schedules (one morning time, one evening time) and counts once toward the five-category budget, as specified in Part 4.
- **Shared notification service:** this app has no shared notification service or package yet. Reminders are specified behaviorally above; the service's own spec, package choice, and native configuration are an ask-first decision at the coding gate. Assumption: requirements Part 4 stays as written regardless of the package chosen.
- **Audio details:** exact play/pause placement per card is assumed as in Part 6 (per-item control, auto-continue on completion, manual navigation or exit stops). Mixed Quranic fragments inside supplications (e.g. verses inside the istiftah supplication) keep the tashkeel treatment of their containing supplication until the verifier (محمود محمد) rules otherwise.
