# Adhkar

> **Last reviewed:** 2026-12-29
> **Status:** Stable

## Purpose & Scope
- **Goal:** let users browse and read azkar with a simple counter, create and manage their own azkar categories, count tasbeeh freely, and schedule reminders, all locally and without an account; the content is a bundled, text-only set of five categories (no audio).
- **Out of scope:** cloud sync or accounts, saved reading progress between sessions, statistics, search, backup/export, sharing as an image, an Android home-screen widget, and time-based category reordering (a full list with reasons lives in `spec.md` under Out of Scope and in `docs/backlog.md`).

## Sources of Truth
- `lib/core/router/features/adhkar_router.dart` (routes, home section composition, cross-screen actions)
- `lib/features/adhkar/presentation/cubits/categories/categories_cubit.dart` (home grid, favorites, category actions)
- `lib/features/adhkar/presentation/cubits/reader/reader_cubit.dart` (reading session, custom/edited categories)
- `lib/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart` (reminder draft, permissions, safe save/delete)
- `lib/features/adhkar/data/repositories/custom_azkar_repository_impl.dart` (the custom-data persistence shape)
- `lib/core/services/notifications/notification_service.dart` (shared notification contract)

## Glossary
| Term | Meaning |
|---|---|
| Zikr | One adhkar item (text, optional virtue, target count). |
| Adhkar | A category of azkar, built-in or user-created. |
| Built-in edit | User changes to a bundled category: target overrides, added items, explicit order. |
| Morning / Evening | Two separate built-in categories (`morning`, `evening`), each with its own reminder schedule. |
| Tasbeeh | The free counter with presets and saved items (`سبحة`/`سبح` wording). |
| Favorite | A category pinned to the front of the home grid; membership only. |

## Architecture & Flow
```mermaid
flowchart TD
  AdhkarTab[Adhkar tab route] --> Categories[CategoriesCubit]
  Categories --> AdhkarRepo[AdhkarRepository]
  Categories --> Favorites[FavoritesRepository]
  Categories --> Custom[CustomAzkarRepository]
  AdhkarRepo --> Bundled[Bundled JSON assets]
  AdhkarRepo --> Custom
  Categories --> Grid[Adhkar tab grid + long-press actions sheet]
  Grid --> Reader[Reader route / ReaderCubit]
  Grid --> Editor[Editor route / CategoryEditorCubit]
  Grid --> Reminder[Reminder sheet / ReminderCubit]
  Reader --> Reminder
  Reminder --> Notifications[NotificationService]
  Reader --> Volume[VolumeButtonsService]
```
The app router composes the adhkar tab from the tasbeeh section and the adhkar category grid, and wires every callback. Their Cubits are scoped to that tab. Categories merge custom data before bundled data, so custom categories lead the stable order and pinned favorites lead everything.

## State & UI
- The home grid is bounded to about two and a half rows and scrolls inside its card; pinned categories render first with a bookmark marker, each group keeping its stable order (pinning never mutates the source list).
- Long-pressing a home card opens the same actions the reader menu offers: pin/unpin, reminder, edit, and restore or delete when they apply.
- The reader shows one card at a time; the screen never scrolls, long text scrolls inside the card. Counters are session-only. Exiting with started-but-incomplete progress confirms first; completing everything closes the reader with feedback.
- The reminder sheet shows one schedule row (time + weekday chips) per category, and shows permission, denied, or error content under the same header.
- Tasbeeh reuses the reading card shape; its ring shows the remaining count at a target and wraps the gauge at 1000 in free mode.
- Counter cards keep the count and decrement visible; reset and each card's other available actions open from a vertical three-dot bottom sheet.
- Empty tasbeeh states show the three presets followed by a create button; the stats card is hidden while all three statistics are zero.
- The saved-tasbeeh list opens edit and delete actions from a vertical three-dot menu on each item.
- In the category editor, built-in items keep a direct edit action; removable items open edit and remove actions from a vertical three-dot menu.

## Data & Storage
All keys live in the single Hive box `app_storage` behind `LocalStorage`; corrupt payloads fall back to defaults and are kept until the next successful write.
- `adhkar_reading_settings` — `{ fontSizeStep, hapticsEnabled, volumeCountingEnabled }`.
- `adhkar_custom_azkar` — `{ customCategories: [{ categoryKey, categoryTitle, items }], builtInEdits: { key: { targetOverrides, addedItems, orderedIds } } }`.
- `adhkar_reminders` — `{ records: [{ categoryKey, notificationId, time, weekdays }], nextNotificationId }`; one record per category, five categories at most. Stored records that still carry the old `variant` field are read and written without it.
- `adhkar_favorite_categories` — `{ keys: [categoryKey, ...] }`; keys of categories that no longer exist are pruned on load.
- `tasbeeh_saved` — saved tasbeeh items, their targets, counts, and the selection.
Bundled content: `assets/json/azkar/` (categories index + 5 category files — morning, evening, after_prayer, sleep, waking_up — 83 items). There is no bundled audio.

## Edge Cases & Limitations
- **Deleted pinned category:** the pin is pruned on the next home load; the grid never reserves a phantom slot.
- **Failed pin write:** the grid keeps its old state and shows the failure; there is no optimistic pin.
- **Reminder delete failure:** the record and its notification schedule stay untouched.
- **Restoring a built-in:** keeps its reminders, because the category still exists after restore.
- **Volume-button counting:** Android only; the setting is disabled with an explanation elsewhere.
- **Text presentation:** line breaks and tashkeel rules are properties of the bundled JSON; the app renders stored text unchanged.
- **Free tasbeeh count:** capped at 9999; the home gauge wraps at 1000.

## Decisions
### D-001: One spec for all adhkar components, implemented in phases
- **Decision:** a single adhkar spec covers reading, tasbeeh, custom azkar, reminders, and favorites; phases P1-P5 implement it, then integration.
- **Reason:** the components share settings, storage patterns, and the home surface.
- **Rejected alternatives:** one spec per component, which would duplicate shared behavior.
- **Date:** 2026-12-16
- **Status:** Active

### D-002: Reader counters are session-only
- **Decision:** per-item counts reset when the reader closes; only tasbeeh counts persist.
- **Reason:** the developer left saved reading progress out of scope for v1.
- **Rejected alternatives:** persisting per-item counts across restarts.
- **Date:** 2026-12-16
- **Status:** Active

### D-003: Favorites store membership, not order
- **Decision:** `adhkar_favorite_categories` stores pinned keys, and the grid keeps its stable order inside the favorites section.
- **Reason:** unpinning must return a category to its old place, which a stored ordered list cannot guarantee.
- **Rejected alternatives:** storing the full grid order, or most-recently-pinned first.
- **Date:** 2026-12-18
- **Status:** Active

### D-004: Bundled content, no backend
- **Decision:** azkar texts ship in the app; there is no backend.
- **Reason:** offline-first and no accounts.
- **Rejected alternatives:** remote hosting (Supabase).
- **Date:** 2026-12-16
- **Status:** Active. **Amended 2026-12-29:** the bundled audio was removed with the dependency (see D-006).

### D-005: One reminder payload with stable notification ids
- **Decision:** reminders persist as one JSON payload (records + `nextNotificationId`); save stores the record before scheduling, delete removes it before cancelling.
- **Reason:** atomic writes and no orphan notifications (one record per category after the 2026-12-29 split).
- **Rejected alternatives:** one storage key per category (partial writes), reusing notification ids after delete.
- **Date:** 2026-12-17
- **Status:** Active

### D-006: Text-only adhkar, five categories, one reminder per category
- **Decision:** every recording and the `just_audio` dependency were removed; the bundled set is morning, evening, after_prayer, sleep, and waking_up (from the `muslim_app` source), and each category has one reminder schedule.
- **Reason:** the developer asked to delete the audio completely and keep only these five categories, with morning and evening as separate cards.
- **Rejected alternatives:** keeping the combined morning/evening category or the per-item play controls.
- **Date:** 2026-12-29
- **Status:** Active

## Tech Debt / Incomplete
- Screenshots (Part 8 box 172) are deferred: the developer closed and merged the feature on 2026-12-18 and will capture the full state set later (checklist kept outside the repo).
- The reminder permission-denied path is covered by widget and cubit tests; the device integration test exercises the granted path only. Deferred with the screenshots (2026-12-18).

## Screenshots
Files under `screenshots/adhkar/`, displayed as one composed showcase sheet (source captures kept beside it):

![Adhkar UI showcase: home and its states, reader, sheets, reminder permission states, tasbeeh, and editor](../../../../screenshots/adhkar/sana-adhkar-showcase.png)
