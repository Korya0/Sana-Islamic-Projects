# Plan P3: Custom azkar

> **Master plan:** `plan.md`
> **Spec lines covered:** Part 3 lines 85-96; Part 5 lines 131-134, 138-140 (validation, forms, feedback).
> **Status:** Approved by developer 2026-12-17 (Gate 2, decisions D1-D5 as proposed, sequential execution). Implementation in progress.
> **Goal:** Users can create their own azkar categories, edit built-in categories within constraints (target edits, added items, restore), and reorder items — all persisted locally and merged with the bundled content at read time.

## Needs first
- Nothing new: `ReorderableListView` is SDK, `LocalStorage`/Hive already exists, no package is required (if one appears mid-phase, stop and ask).

## Owns
Custom slices under `lib/features/adhkar/{data,domain,presentation}/**` (custom store, editor cubit/views), `test/features/adhkar/**` for the same. Shared-file edits (router, DI, ARB, storage keys, constants) are listed under Handed to integration and applied at the wiring task under this plan's approval.

## Reuse strategy (from P1/P2, verified patterns)
- Reader and categories cubits keep their current interfaces: merging happens inside `AdhkarRepositoryImpl`, which gains the custom repository as a dependency. No reader/home behavior changes when no custom data exists (guarded by existing P1 tests staying green).
- Validation primitives come from `TasbeehValidators` (`arabicLetters`, `normalizeText`, `isDuplicate`); a thin `CustomAzkarValidators` adds the category rules. Formatters follow the P2 split: pure rules in domain, `CustomAzkarFormFormatters` in `presentation/utils`.
- The tasbeeh form's proven patterns carry over: input formatters (digits-only target, length caps), live validation messages under fields, `PopScope` routing back through the discard confirmation, submit-in-flight guard, and the mutate → `Result` → toast/rollback discipline from the P2 review fixes.

## Review Focus (spec-implied failure modes, most likely first)
- Editing a built-in category while reading it removes or retargets the item on screen → the session clamps counts/index and never crashes (line 91, task 7).
- Corrupt custom payload in storage → bundled categories stay usable and the payload is not destroyed (lines 139-140, task 2).
- A category name duplicating an existing one modulo whitespace → rejected before save (line 132, task 1).
- Saving a custom category with zero items, or removing the last item → blocked in the editor (line 85, task 4).
- Double-tapping Save or a failed save write → draft kept, error shown, retry does not duplicate the category (lines 138-139, task 4).

## Decisions needed at Gate 2
- **D1 — Edit/delete/restore entry points (recommended: reader options menu).** The reader's three-dot action currently opens settings directly; it becomes a small menu sheet: Settings / Edit category / Delete category (custom only) / Restore original (built-in, only when modified). Alternative: long-press on the home tile. The reader menu also satisfies line 91 (editing while reading) naturally.
- **D2 — Category editor layout.** Header: back, title, text Save at the end (disabled until valid/changed). Body: an "add zikr" text+icon button in the body header above the name field (line 94, no floating button), then the name field labeled «اسم قسم الأذكار» with a red `*`, then the items list.
- **D3 — Zikr target (recommended: optional field, empty saves as 1).** The reader needs a positive target; the form field accepts 1..9999 (digits only) and defaults to 1.
- **D4 — Category name cap (recommended: 50 characters)** via a length-limiting formatter; minimum 3 Arabic letters like every text field (line 131).
- **D5 — Virtue field (recommended: optional free text, max 500, no letter minimum).** Line 131's three-letter rule is applied to required fields (name, zikr text).

## Key interfaces (locked by this plan)
- Domain: `CustomAzkarData { List<CustomCategory> customCategories; Map<String, BuiltInEdit> builtInEdits }`, `CustomCategory { AzkarCategory category; List<AzkarItem> items }`, `BuiltInEdit { Map<int,int> targetOverrides; List<AzkarItem> addedItems; List<int>? orderedIds; bool get isModified }` (an entry exists ⇒ modified).
- Repository: `CustomAzkarRepository.read()` → `Future<CustomAzkarData>` (empty defaults on corrupt data, payload preserved until the next successful write, mirroring the tasbeeh store) and `write(data)` → `Future<Result<void>>`.
- Persisted JSON (single `LocalStorage` value): `customCategories: [{key, title, items:[{id,text,description,targetCount}]}]`, `builtInEdits: {categoryKey: {targetOverrides: {"<id>": target}, addedItems: [...], orderedIds: [...]?}}`. Custom category keys are `custom_<n>` with `n` = max existing suffix + 1 (never length-based, so delete+create cannot collide). Custom/added item ids are max-existing-id + 1 within their category.
- Resolution in `AdhkarRepositoryImpl.getCategories/getItems`: bundled categories in bundled order, then custom categories in creation order (`cardTitle` = name). Bundled items take `targetOverrides`, then `addedItems`; when `orderedIds` is present, items sort by their index in it (unlisted items keep relative order after listed ones). Originals for editing = resolved items not in `addedItems` (by id) — no bundled-source access needed in the editor.
- Editor: `CategoryEditorCubit` loads by mode (`create` when no key, `custom`, `builtIn`). Original items in built-in mode are target-editable only and not removable (lines 90); the name field is locked in built-in mode. `save()` persists the full target-override map for originals, the added items, and the draft order; `deleteCustom()` and `restoreBuiltIn()` write through the same repository and return `Result`. On failure the draft is kept untouched.
- Reader session: `ReaderCubit.applyUpdatedItems(List<AzkarItem>)` replaces items, clamps each count to its new target, resizes the counts list, and clamps the current index (line 91).
- Routes: `/editor/new` (create) and `/editor/:categoryKey` (edit). The zikr form is a full-screen route pushed from the editor and pops with the saved item (or null); the editor draft lives in its cubit, so returning never loses it (line 86).

## Tasks
| # | Task | Covers (requirement) | Check | Size |
|---|---|---|---|---|
| 1 | Domain: `CustomAzkarData`/`CustomCategory`/`BuiltInEdit` value types + `CustomAzkarValidators` (name: ≥3 Arabic letters, ≤50 chars, not a duplicate of existing titles normalized; zikr text: ≥3 Arabic letters, ≤500, not a duplicate sibling; target 1..9999) + `AdhkarLimits.customCategoryNameMax = 50` | Part 3 lines 85, 94; Part 5 lines 131-133 | `flutter test test/features/adhkar/domain` | S |
| 2 | Data: manual JSON models for the payload + `CustomAzkarRepositoryImpl` over `LocalStorage` (tolerant read, corrupt payload preserved, `Result` writes) + in-memory fake | Part 5 lines 138-140 | `flutter test test/features/adhkar/data` | M |
| 3 | Resolution merge in `AdhkarRepositoryImpl` (constructor gains the custom repository): categories and items as defined above; empty custom data reproduces today's bundled behavior exactly | Part 3 line 88; Part 5 line 139 | `flutter test test/features/adhkar/data` + all P1 tests green | M |
| 4 | `CategoryEditorCubit`: load create/custom/built-in drafts, name/items ops (add, update, remove with built-in constraints, drag `move`), dirty tracking against the loaded snapshot, `canSave` (valid name/items, changed), `save/deleteCustom/restoreBuiltIn` returning `Result` with the draft kept on failure | Part 3 lines 85, 87, 89-90, 92 | `flutter test test/features/adhkar/presentation/cubits` | M |
| 5 | Category editor screen (full-screen): D2 layout, name field with red `*` and live message, `ReorderableListView` items with drag handles, per-item edit/remove (remove hidden for originals; text editing locked for originals), header Save, `PopScope` discard confirmation | Part 3 lines 87, 93-95 | `flutter test test/features/adhkar/presentation` | M |
| 6 | Zikr form screen (full-screen push): fixed-height scrolling text field, optional virtue with `(اختياري)`, digits-only target formatted by `CustomAzkarFormFormatters`, originals in target-only mode, returns the item to the editor draft, `PopScope` discard | Part 3 lines 86, 90, 93-95; Part 5 line 134 | `flutter test test/features/adhkar/presentation` | M |
| 7 | Reader session apply + entry points: `ReaderCubit.applyUpdatedItems` with clamping; reader options menu (Settings / Edit / Delete custom / Restore built-in) with confirmation dialogs, applying edits to the live session and toasting failures | Part 3 lines 91-92; Part 5 line 138 | `flutter test test/features/adhkar/presentation` | M |
| 8 | Wiring: `/editor` routes, home add tile opens create and reloads categories on return, DI registrations, storage key, `adhkar_*` ARB keys, delayed-skeleton wrapper for the home categories loading (skeleton only after ~300 ms, line 96) | Enables Part 3 in the running app; Part 3 line 96 | `flutter analyze` + `flutter test` | S |
| 9 | Integration test: create a custom category with two azkar → it appears on the home grid → open and count in the reader → restart shows it persisted; edit a built-in target and confirm the reader uses it | Part 3 lines 88-91 subset | `flutter test integration_test/adhkar_custom_test.dart -d <device>` | M |

## Checkpoint
- C6 (after task 8): `flutter run` -> add tile creates a custom category -> add/edit/reorder/remove azkar -> save -> it sits in the grid after restart -> edit a built-in target, add an item, restore it -> delete a custom category -> discard confirmations ask -> settings unaffected.
- C7 (after task 9 + full `flutter test`): P3 ready for the independent code review; the developer marks spec boxes.

## Handed to integration
- `storage_keys.dart`: the custom azkar payload key. `service_locator.dart`/`adhkar_di.dart`: custom repository singleton, editor cubit factory, `AdhkarRepositoryImpl` gains the custom dependency. `adhkar_router.dart`: `/editor` routes, home add-tile flow with categories reload, reader menu wiring. `app_ar.arb`: editor/zikr-form/menu keys (+ gen-l10n). `app_constants.dart`: the skeleton reveal delay.

## Risks
- The merge in task 3 touches every category/item read — bundled order and P1 reader behavior must stay byte-identical with empty custom data (existing suites are the guard).
- Drag reorder inside a scrollable column at 200% text scale (task 5 check includes a 2.0-scale pump, P2 pattern).
- Built-in overrides are keyed by bundled item id; a future bundled-data change must keep ids stable or overrides silently drop (resolution ignores unknown ids by design).
- The reader options menu changes a P1 interaction (three-dot used to open settings directly) — D1 is the developer's to confirm at Gate 2.
