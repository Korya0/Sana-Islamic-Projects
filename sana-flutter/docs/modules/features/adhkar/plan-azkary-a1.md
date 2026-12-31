# Plan A1: Content conversion and data foundation

> **Master plan:** `plan-azkary.md`
> **Spec:** `spec-azkary.md` (Parts 4 and 5; Out of Scope cleaning rules)
> **Status:** approved 2026-12-30 ("موافق على كل دا ابدا")
> **Goal:** Replace the bundled adhkar assets with the approved Azkary content and move the domain/data layer to string ids, groups, collections, and Quranic duas, with every existing adhkar screen and test compiling and passing.

## Needs first (approved 2026-12-30)
- Delete `assets/json/azkar/{categories,morning,evening,after_prayer,sleep,waking_up}.json` and replace them with 4 converted files in the same folder.
- Schema change: item ids become strings, categories gain a kind/group, and groups, shelves, and Quran surahs are added to the repository. Persisted custom-azkar edits accept both old numeric and new string ids.

## Data rules (from spec-azkary.md and the approved Chat decisions)
- Source: `C:/Sana-Islamic-Projects/azkary/assets/content/` (`adhkar.json`, `categories.json`, `collections.json`, `quran_duas.json`; `tib.json` deleted).
- Drop `source`, `virtue`, `grading`, and per-entry source overrides.
- Item text = `uthmani` when present, else `text`. An item with `uthmani` is type `quran`; every other item is type `dhikr` (including `hisn-161`).
- `repeat` becomes `count` (default 1 for Quranic duas).
- `lead` on `hisn-001` and `hisn-025` becomes prefix `istiadha` and is not repeated in `text`.
- Quranic duas: `corrected` replaces `text` when present; surah number/name are kept; reader category key is `quran-<surah number>`.

## Output asset schema (`assets/json/azkar/`)

- `categories.json`: `{"groups":[{"id","title"}],"categories":[{"id","title","group","itemIds":[...]}]}`
- `items.json`: `[{"id","text","count","type?","prefix?"}]` — all 274 adhkar + 106 collection adhkar
- `collections.json`: `{"shelves":[{"id","title","categories":[{"id","title","itemIds":[...]}]}]}`
- `quran_duas.json`: `{"surahs":[{"number","name","duas":[{"id","ayahs","text"}]}]}`

## Owns
`assets/json/azkar/**`, `lib/core/constants/app_assets.dart`, `lib/features/adhkar/domain/**`, `lib/features/adhkar/data/**`, `test/helpers/fake_adhkar_repository.dart`, adhkar data/domain tests, and the minimal compile fixes in `lib/features/adhkar/presentation/**` and their tests.

---

## Task 1: Convert the Azkary assets
**Files:** create `assets/json/azkar/{categories,items,collections,quran_duas}.json`; delete the 6 old asset files.

- [ ] **Step 1:** Run the conversion (throwaway Node script in temp, not committed) applying the data rules above.
- [ ] **Step 2:** Verify the output counts: 11 groups, 133 categories, 274 + 106 = 380 unique items, 3 shelves / 9 categories, 29 surahs / 56 duas; no `source`, `virtue`, `grading`, or `uthmani` keys remain; `hisn-001` and `hisn-025` have prefix `istiadha` and Uthmani text without the istiadha; `hisn-051`/`hisn-125` are type `quran`; `hisn-161` is type `dhikr`; the surah 3 dua `quran-3-8` has the corrected text.
- [ ] **Step 3:** Delete the old assets (`categories.json` is overwritten by the new format; remove the 5 per-category files).

## Task 2: Domain entities and repository contract
**Files:** `domain/entities/azkar_item.dart`, `azkar_category.dart`, `custom_azkar_data.dart`, new `azkar_group.dart`, `azkar_shelf.dart`, `azkar_surah.dart`, `domain/repositories/adhkar_repository.dart`, `domain/utils/next_item_id.dart`; tests `azkar_entities_test.dart`, `custom_azkar_data_test.dart`.

- [ ] `AzkarItem.id` becomes `String`; add optional `surahName` for Quranic duas; equality/hash/`copyWith` updated.
- [ ] `AzkarCategory` gains `kind` (`builtIn`, `collection`, `quran`, `custom`; default `builtIn`) and nullable `groupId`.
- [ ] New entities: `AzkarGroup(id, title)`, `AzkarShelf(id, title, categories)`, `AzkarSurah(key, number, name)`.
- [ ] `AdhkarRepository` adds `getGroups()`, `getShelves()`, `getQuranSurahs()`.
- [ ] `BuiltInEdit.targetOverrides` becomes `Map<String, int>` and `orderedIds` becomes `List<String>?`.
- [ ] Add a string-id generator for user-added items (next free numeric string id, e.g. `1`, `2`, ... or `custom_...` if present) and keep `nextPositiveId` for tasbeeh.
- [ ] Update entity tests; add tests for the new entities and the new id generator.

## Task 3: Data models, data source, repository
**Files:** `data/constants/azkar_category_keys.dart`, `azkar_item_keys.dart`, new keys for the new assets if needed; `data/models/azkar_category_model.dart`, `azkar_item_model.dart`, new `azkar_shelf_model.dart`, `azkar_surah_model.dart`, `bundled_categories_model.dart`; `data/data_sources/bundled_adhkar_data_source.dart`; `data/repositories/adhkar_repository_impl.dart`; `data/models/custom_azkar_model.dart`, `json_parse_helpers.dart`; `core/constants/app_assets.dart`; tests `azkar_models_test.dart`, `azkar_item_model_quran_test.dart`, `bundled_adhkar_data_source_test.dart`, `adhkar_repository_impl_test.dart`, `custom_azkar_model_test.dart`, `custom_azkar_repository_impl_test.dart`.

- [ ] Parse the new `categories.json` (groups + categories + `itemIds`), `items.json`, `collections.json`, `quran_duas.json`; load them lazily from the data source.
- [ ] `getCategories()` returns all reader categories: custom categories first (kind `custom`), then built-in حصن المسلم categories (kind `builtIn`, with `groupId`), collection categories (kind `collection`), and Quran surah categories (`quran-<n>`, title `سورة <name>`, kind `quran`).
- [ ] `getShelves()` returns the 3 shelves with their categories; `getGroups()` returns the 11 groups; `getQuranSurahs()` returns the 29 surahs.
- [ ] `getItems(key)` resolves: custom category → its items; `quran-<n>` → surah duas mapped to `AzkarItem` (count 1, type `quran`, surah number/name); built-in or collection category → its `itemIds` in order. Built-in edits apply to bundled categories (string ids); unknown keys return a failure.
- [ ] `CustomAzkarDataModel` reads string item ids and numeric keys from old payloads without throwing (`id` accepts string or number), writes string ids; `targetOverrides` keys and `orderedIds` are strings; old numeric ids stay as their string form.
- [ ] Update `FakeAdhkarRepository` with the new methods and default empty results.
- [ ] Update all data/domain tests to the new schema and add tests for groups, shelves, Quran surahs, Uthmani selection, prefix, and `hisn-161`.

## Task 4: Compile fixes in presentation and remaining tests
**Files:** `presentation/cubits/editor/category_editor_cubit.dart`, `presentation/cubits/editor/category_editor_state.dart` (if needed), `presentation/widgets/editor/zikr_form_sheet.dart`, `presentation/views/category_editor_view.dart`, `presentation/views/adhkar_reader_view.dart`, `presentation/cubits/reader/reader_cubit.dart`; tests using integer item ids in `test/features/adhkar/**`.

- [ ] Editor: `removeItem(String id)`, string id generation for added items, custom categories created with kind `custom`, filter/rename logic unchanged.
- [ ] Reader: counts-by-id map keyed by `String`; `_itemKeys` in the reader view keyed by `String`; `ValueKey` strings adapt.
- [ ] Zikr form sheet: new-item placeholder id becomes `''`.
- [ ] Update test fixtures and assertions from integer ids to string ids; keep every behavioral assertion.
- [ ] `FakeAdhkarRepository` supports custom items (`customCategoryFor` path is in the real repository; tests using fakes keep working).

## Task 5: Verification and docs
- [ ] `dart format lib test`.
- [ ] `flutter analyze` → `No issues found!`.
- [ ] `flutter test test/features/adhkar` → all pass; then `flutter test` → all pass.
- [ ] Update `status.md` (feature and root) and the phase table in `plan-azkary.md`.
- [ ] No commit unless the developer asks.
