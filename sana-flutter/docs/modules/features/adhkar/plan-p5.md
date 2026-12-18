# Plan P5: Favorites pinning

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 1 line 27 (pin a built-in or custom category to a favorites section at the start of the home grid and unpin it later; unpinned categories keep their stable order) and line 26 (long-pressing a category opens its actions: edit, restore original built-in content when applicable, delete when applicable). Part 1 line 28 (the morning/evening time badge) was cancelled by the developer on 2026-12-18 and is not part of this phase; the spec line was removed.
> **Status:** Approved by developer 2026-12-18 («ابدا تنفيذ»), decisions D1-D3 as recommended. Implemented and tested; awaiting the device checkpoint.
> **Goal:** The home grid can float pinned categories to a favorites section and mark them, persisted locally, without ever changing the grid's stable order.

## Needs first
- No new packages, permissions, or native config: storage is the existing `LocalStorage`, the icons come from the existing Solar icon font.
- Developer answers to the Gate 2 decisions below (D1-D3), or one «نفذ» to accept all three recommendations.

## Owns
Favorites storage + domain rules under `lib/features/adhkar/{domain,data}/**`, the home-grid additions under `lib/features/adhkar/presentation/widgets/adhkar_home_section/**`, the `CategoriesCubit`/state extension, and their tests. Shared-file edits (storage key, DI, ARB, `AppPressable` long-press) are listed under Handed to integration.

## Reuse strategy
- Storage mirrors the reading-settings store: one `LocalStorage` key, tolerant read (corrupt payload -> empty defaults, payload kept until the next successful write), `Result` writes, a JSON model beside the entity.
- The pin action mirrors the reader's options sheet: a one-row `AppBottomSheet` entry with an icon and a label, opened by long-pressing a home card (the actions surface the spec already assigns to long-press).
- The grid keeps its single bounded `GridView` and only reorders the same category list; the add cell stays last.

## Review Focus (spec-implied failure modes, most likely first)
- A pinned custom category is deleted -> its stored key must be pruned on the next load and the grid must not reserve a phantom slot.
- A favorites write fails -> the grid must keep the old state (no optimistic pin) and show the failure, never a pin that disappears on restart.
- Corrupt or duplicated favorites payload -> empty/unique favorites, the grid still renders, and the payload is preserved until a successful write.
- Unpin -> the category returns to its exact stable position (the pinned order is only a view, never a mutation of the source list).
- Pinning a category while the list is still loading or failed -> the action is unavailable, never a crash on a missing state.
- Pin marker at 2.0 text scale -> no overflow, the card title still readable, semantics label present.

## Decisions needed at Gate 2
- **D1 - Pin entry point (recommended: long-press on a home card opens a one-action sheet with pin/unpin).** The spec already assigns category actions to long-press on the home card (Part 1 line 26), and P5 owns only the home grid. Alternatives: the reader's three-dot menu (discoverable but adds favorites plumbing to the reader route) or the section options sheet (a new management surface).
- **D2 - Favorites presentation (recommended: pinned cells first in the same grid, with a small bookmark marker; no separate label row).** The grid is bounded to ~2.5 rows and one card; a labeled sub-section costs height and a second grid. Alternative: a labeled «المفضلة» group above a divider.
- **D3 - Order inside the favorites section (recommended: keep the grid's stable order; pinning only moves a category to the front region).** Alternative: most-recently pinned first (pin order stored).

## Key interfaces (locked by this plan)
- Domain: `FavoriteCategoriesData { List<String> keys; bool contains(String key); FavoriteCategoriesData toggled(String key); FavoriteCategoriesData retaining(Set<String> available); }` (immutable, equality by keys; toggling appends and retaining prunes while preserving order).
- Repository: `FavoritesRepository.read()` -> `Future<FavoriteCategoriesData>` (empty defaults on corrupt data) and `write(data)` -> `Future<Result<void>>`.
- Storage: key `adhkar_favorite_categories` in the existing box; payload `{ "keys": ["morning_evening", "custom_..."] }`.
- Cubit: `CategoriesLoaded` gains `List<String> favoriteKeys` with `bool isFavorite(String key)`; `CategoriesCubit.toggleFavorite(String key)` -> `Future<Result<void>>` (write first, emit on success; the current state is untouched on failure).
- Widgets: `AdhkarHomeGrid`/`AdhkarHomeGridCell` gain `favoriteKeys` and `onCategoryLongPress`; the marker uses `AppIcons.bookmark` with a semantics label.

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Domain: `FavoriteCategoriesData` (toggle/prune/equality) | Line 27 | `flutter test test/features/adhkar/domain` | S |
| 2 | Data: `FavoriteCategoriesModel`, `FavoritesRepository` contract + `FavoritesRepositoryImpl` (tolerant read, `Result` write) + storage key | Line 27 | `flutter test test/features/adhkar/data` | S |
| 3 | `CategoriesCubit`: load favorites with categories (prune orphans best-effort), `toggleFavorite` (safe write, no state change on failure), `favoriteKeys` in `CategoriesLoaded` | Line 27 | `flutter test test/features/adhkar/presentation/cubits` | M |
| 4 | Home grid: pinned-first ordering helper, bookmark marker with semantics, long-press action sheet (pin/unpin) and failure toast | Line 27 | `flutter test test/features/adhkar/presentation/widgets/adhkar_home_section` | M |
| 5 | Wiring: DI (favorites repository into `CategoriesCubit`), ARB keys (+ gen-l10n), `AppPressable.onLongPress`, master-plan/status rows | Enables Part 1 line 27 in the running app | `flutter analyze` + `flutter test` | S |
| 6 | Full suite + on-device checkpoint below | Part 1 line 27 | `flutter test` + manual run | S |

## Checkpoint
- C10 (after task 5): `flutter run` -> home grid -> long-press any category -> «تثبيت في الرئيسية» -> it moves to the start with a bookmark marker -> long-press it again -> «إلغاء التثبيت» -> it returns to its old place -> restart the app and the favorites survive -> pin a custom category, delete it from the reader, come back: it is gone from the grid and from storage.
- C11 (after task 6 + full `flutter test`): P5 ready for the independent code review; the developer marks the spec box.

## Handed to integration
- `storage_keys.dart`: `adhkarFavoriteCategories`.
- `adhkar_di.dart`: `FavoritesRepository` singleton and the `CategoriesCubit` constructor gets it.
- `app_ar.arb`: pin/unpin labels, pinned marker semantics (+ gen-l10n). No new route.
- `app_pressable.dart`: optional `onLongPress` (default null keeps every existing usage identical).

## Scope extension (developer, 2026-12-18)
The home long-press sheet mirrors the reader menu in one place: pin/unpin (line 27), reminder (Part 4), edit, restore original, and delete (line 26). Added work: `CategoriesCubit.deleteCustomCategory`/`restoreBuiltInCategory` with their tests, the extended sheet with its tests, and the router actions (reminder sheet, editor, confirmations, reminder cleanup after delete). The checkpoint also checks that all five actions behave like the reader menu.

## Risks
- Long-press is undiscoverable on its own: the pinned marker is the visible feedback, and the spec's future full actions sheet will grow from the same gesture.
- Extending `CategoriesCubit` couples home display state to category loading; if the pin entry point later moves to the reader (D1 alternative), the favorites part splits into its own cubit. The repository and domain stay unchanged, so that cost is one plumbing change.
- `AppPressable` is used everywhere; its new parameter must stay optional and its existing consumers' tests must stay green.
