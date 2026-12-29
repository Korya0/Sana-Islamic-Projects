# Unified Counters, Tasbih Polish & Shared Image-Sharing Plan

> **Status:** Approved — ready for implementation by executing agent (do not change decisions without owner confirmation).
> **Scope:** Cross-feature plan covering `core/`, `features/quran/`, `features/adhkar/` (Adhkar Reader + Tasbih), and `features/names_of_allah/`.
> **Standards referenced:** `AGENTS.md`, `.agents/standards/{project,architecture,ui,code-style,documentation,testing}.md`.

---

## 1. Goals (Summary of Owner Request)

1. **Unify all counters (Adhkar & Tasbih):** count **up** (ascending) everywhere, display `current / target` with distinct colors for the current count vs. `/ target`, allocate room for multi-digit values, replace the unrealistic `999,999,999` (~1 billion) cap with a realistic maximum, and avoid showing a scary cap for open-ended (no-target) items.
2. **Clean up Tasbih initial state:** remove the animated underline sweep from the 3 preset suggestion chips.
3. **Fix Quran Share-as-Image issues:**
   - Enable/wire multi-ayah selection (investigate whether `packages/quran_library` supports it).
   - Fix the Quranic font mismatch between the share card image and the reader.
   - Fix the line-height mismatch between the share card image and the reader.
   - Fix the broken Surah name rendering/shaping on ALL surahs in the share card (e.g., `الاع راف` / `الان عام` with disconnected letters and mismatched font).
   - Fix Quranic diacritics (تشكيل) appearing overlapping/clumped or too faint/light in the exported share image.
4. **Extract a shared Image-Sharing Service in `core/`:** generalize the proven Quran share-as-image pipeline so Quran, Adhkar, Tasbih, and Names of Allah share one engine with zero duplicated logic.
5. **Define distinct visual styles before building:**
   - **Quran:** authentic Mushaf style (existing, refined with font/line-height fixes).
   - **Adhkar (Quranic item):** follows the Quran Mushaf style.
   - **Adhkar (regular dhikr) & Tasbih:** dedicated Adhkar card style (harmonious with the Quran aesthetic, without reusing the Quran surah-banner pattern).
   - **Names of Allah:** dedicated Names card style (**`nameArabic`** + **`shortMeaning`** + **Quranic evidence**), triggered from two new header icon actions (**Copy** and **Share as Image**) inside `NameDetailSheet`.
   - **Unified Quranic evidence rendering:** upgrade **Names of Allah** Quranic evidence (in `asma_allah_alhusna.json` / `NameEvidenceModel`, inside `NameDetailSheet`, AND inside its share card) to use the exact same authentic Mushaf style as Adhkar Quranic items (`surahSvgBanner.svg` + `surahName` font + `hafs` font at `lh18` + `﴿ayah﴾` end markers).
   - **Tasbih:** add **Copy** and **Share as Image** actions (text only on the share card).

---

## 2. Codebase Findings (Verified Against `lib/` and `packages/quran_library/`)

| Area | Current State in Code | Root Cause / Exact Gap |
|---|---|---|
| **1 billion counter cap** | `AdhkarLimits.countCap = 999999999` (`lib/features/adhkar/domain/constants/adhkar_limits.dart`); `AppNumberFormatter.compact` rounds `999,999,999` up to `١ مليار`. | Cap is unrealistically large for daily/custom dhikr and leaks visually in compact displays. |
| **Countdown vs. count-up** | `AdhkarCounterRing.displayValue` (`lib/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart`) renders `target - count` (countdown) while `isAboveTarget` and `target == null` render `count` (count-up). `TasbeehDotRing` (`lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart`) renders `count` (count-up). | Two different mental models across counters and inside the same ring widget. |
| **Tasbih preset chip underline** | `TasbeehPresetChips._PresetChip` (`lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart`) uses `AppTextButton`, which unconditionally wraps its child in `AppUnderlineSweep` (`lib/core/widgets/controls/app_text_button.dart`). | `AppTextButton` lacks a flag to disable the attention underline for bordered chip contexts. |
| **Multi-ayah selection in Quran** | `packages/quran_library` **already supports multi-select**: `QuranCtrl.instance.isMultiSelectMode` (`RxBool`), `setMultiSelectMode(bool)`, and `toggleAyahSelectionMulti(int ayahUniqueNumber)` (wired in `qpc_v4_flowing_text.dart:233` and `rich_text_build.dart:266`). | `QuranLibraryReader` (`lib/features/quran/presentation/widgets/reader/quran_library_reader.dart`) never enables `isMultiSelectMode`, so every selection clears the previous ayah. |
| **Quran share card font mismatch** | `AppTextStyles.quranShareText` (`lib/core/theme/fonts/app_text_styles.dart:173`) uses `_quran` (`AppFontsFamily.quran` = `AmiriQuran`). | The reader (`AppTextStyles.fontQuranReadingW400Primary`) and `packages/quran_library` use `AppFontsFamily.hafs` with `package: AppFontsFamily.quranLibraryPackage`. |
| **Quran share card line height mismatch** | `QuranShareKeys.textLineHeight = 2.0` (`lib/features/quran/data/constants/quran_share_keys.dart:61`). | The reader uses `AppConstants.lh18` (`1.8`) inside `AppTextStyles.fontQuranReadingW400Primary`. |
| **Broken Surah name shaping in share card (42 / 114 surahs)** | `AyahShareCard` (`lib/features/quran/presentation/widgets/share/ayah_share_card.dart:108-115`) renders `first.surahName` using `AppTextStyles.quranShareSurahTitle` (`Cairo` variable font, missing explicit `textDirection: TextDirection.rtl`). | **Exact root cause verified in `packages/quran_library/assets/jsons/surahs_name.json.gz`:** 42 of 114 surah names contain **Uthmanic codepoints** that `Cairo` does not have — specifically `U+06E1` (small high dotless head of khah / Uthmanic sukun `ۡ`, e.g., `الأَنۡعَامِ`, `الأَعۡرَافِ`, `العَصۡرِ`) and `U+0671` (Alef Wasla `ٱ`, e.g., `ٱلْفَاتِحَةِ`). When HarfBuzz/Flutter shapes Arabic in `Cairo` and hits `U+06E1` mid-word, it splits the run to a fallback font, breaking cursive joining and producing mixed fonts/disconnected letters (`الاع راف`, `الان عام`, `العص ر`). Surahs without those codepoints (e.g., `سُورَةُ الفَلَقِ`, `سُورَةُ النَّاسِ`) only use standard tashkeel (`U+064E`, `U+0650`, `U+0651`) which `Cairo` supports, so they look fine. Meanwhile `SurahHeaderWidget` (`surah_header_widget.dart:111-123`) avoids this entirely by rendering `surahNumber.toString()` with `fontFamily: 'surahName'`, `package: 'quran_library'`. |
| **Quranic diacritics overlapping / too faint in share image** | Share card uses `AmiriQuran` (`_quran`) with `textLineHeight: 2.0` and `QuranShareKeys.defaultPixelRatio = 1.0`, rendered inside `FittedBox` / `RepaintBoundary`. | Switching to `AppFontsFamily.hafs` (`quran_library`) at `AppConstants.lh18` aligns glyph/diacritic metrics with the reader; raising `pixelRatio` (e.g., `2.0` — verify memory/file-size) and removing unnecessary `AmiriQuran` mismatch prevents thin/faint or clumped tashkeel rasterization. |
| **Quran share pipeline** | `AyahShareRenderer`, `AyahShareExportService`, `AyahShareMeasurer`, and `AyahShareSheet` all live under `lib/features/quran/`. | Because features cannot import other features (`architecture.md`), Adhkar/Tasbih/Names of Allah cannot reuse them until promoted to `lib/core/`. |
| **Bottom sheet header actions** | `AppSheetHeader` (`lib/core/widgets/overlays/app_sheet_header.dart`) supports only `close` + `title` + optional `save` text button. | `NameDetailSheet` needs two trailing icon actions (**Copy** and **Share as Image**) in the header. |
| **Existing clipboard helper** | `copyTextToClipboard` already exists in `lib/core/utils/clipboard_copy.dart`, and `buildAdhkarCopyText` exists in `lib/features/adhkar/presentation/utils/adhkar_copy_text.dart`. | Reuse directly — do not duplicate clipboard logic. |

---

## 3. Architecture & Shared Rules Check

- **No cross-feature imports:** shared share rendering, measurement, export, and sheet shell move to `lib/core/`.
- **One-shot feedback:** `copyTextToClipboard` and share actions stay in services/helpers, never inside unrelated cubits.
- **Tokens & l10n:** zero raw colors, sizes, durations, or Arabic strings in widgets. Every visible `Text` uses `AppTextStyles`. All new keys go in `lib/core/l10n/app_ar.arb`.
- **Directional geometry:** `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`.
- **Accessibility & scaling:** 48x48 minimum tap targets (`AppPressable`), semantic labels announce full un-abbreviated values (`current` of `target` or free `current`), tested at `textScaler: 2.0`.
- **Package boundary:** `packages/quran_library` stays free of `share_plus`, Sana colors, and Sana branding.

---

## 3A. Parallel Execution Map (Waves & Subagent Ownership)

To run multiple subagents **simultaneously with zero file conflicts**, execute in **3 Waves**:

```mermaid
flowchart TD
  W0["Wave 0 — Coordinator (Sequential)<br/>Shared core tokens, l10n, services, widgets"]
  W0 --> SA["Wave 1 — Subagent A<br/>Quran Share Fixes & Multi-Select"]
  W0 --> SB["Wave 1 — Subagent B<br/>Ascending Capsule Counters & Tasbih Chips"]
  W0 --> SC["Wave 1 — Subagent C<br/>Adhkar/Tasbih Share Cards & Sheet Headers"]
  W0 --> SD["Wave 1 — Subagent D<br/>Names of Allah Schema, UI & Share Card"]
  SA --> W2["Wave 2 — Verifier (Sequential)<br/>format, analyze, tests, docs, screenshots"]
  SB --> W2
  SC --> W2
  SD --> W2
```

| Wave | Agent | Depends On | Owned Files (Strict Write Boundary) | Covers |
|---|---|---|---|---|
| **Wave 0** | **Coordinator** (single agent) | — | `lib/core/theme/fonts/app_fonts_family.dart`, `lib/core/theme/fonts/app_text_styles.dart`, `lib/core/utils/text/arabic_text.dart`, `lib/core/l10n/app_ar.arb` (+ gen-l10n), `lib/core/widgets/quran/**`, `lib/core/services/share/**`, `lib/core/widgets/share/**`, `lib/core/widgets/overlays/app_sheet_header.dart`, `lib/core/widgets/overlays/app_bottom_sheet.dart`, `lib/core/widgets/controls/app_text_button.dart`, `lib/core/di/service_locator.dart` | Phase 2 + shared core pieces of Phases 1, 3, 5, 6 |
| **Wave 1** | **Subagent A** (parallel) | Wave 0 | `lib/features/quran/**`, `packages/quran_library/lib/src/quran/presentation/widgets/ayah_menu_dialog.dart`, `test/features/quran/**` | Phase 1 (Quran card fixes + `hafs` + `lh18` + `surahName` + multi-select + migrate to core share service) |
| **Wave 1** | **Subagent B** (parallel) | Wave 0 | `lib/features/adhkar/domain/constants/adhkar_limits.dart`, `lib/features/adhkar/domain/validators/**`, `lib/features/adhkar/presentation/widgets/reader/adhkar_counter_ring.dart`, `lib/features/adhkar/presentation/widgets/common/adhkar_counter_tap.dart`, `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_dot_ring.dart`, `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart`, matching `test/features/adhkar/**` | Phase 4 (`999,999` cap, ascending, `current / target` & `current / ∞`, capsule pill) + Phase 5 (`showUnderline: false`) |
| **Wave 1** | **Subagent C** (parallel) | Wave 0 | `lib/features/adhkar/presentation/widgets/share/**`, `lib/features/adhkar/presentation/widgets/reader/adhkar_quran_block.dart`, `lib/features/adhkar/presentation/widgets/reader/adhkar_reader_item.dart`, `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart`, `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_actions_sheet.dart`, `lib/features/adhkar/presentation/widgets/editor/editor_item_actions_sheet.dart`, `lib/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_category_actions_sheet.dart`, matching `test/features/adhkar/**` | Phase 3 (Adhkar/Tasbih share cards + Quranic banner reuse) + Phase 6 (Adhkar action sheet headers) |
| **Wave 1** | **Subagent D** (parallel) | Wave 0 | `assets/json/names_of_allah/asma_allah_alhusna.json`, `lib/features/names_of_allah/**`, `test/features/names_of_allah/**` | Phase 3 (Names JSON schema + Mushaf evidence UI + header Copy/Share + Names share card) + Phase 6 (`NameDetailSheet` header title) |
| **Wave 2** | **Verifier** (single agent) | Subagents A, B, C, D | No feature edits unless fixing integration issues; `docs/decisions.md`, feature READMEs, `status.md` | Phase 7 (format, analyze, full test suite, independent review, docs, screenshot list) |

> **Rule for parallel subagents:** Subagents A, B, C, and D must **not** edit `lib/core/**` or `app_ar.arb` — all shared keys, tokens, and widgets are created once in **Wave 0** before Wave 1 starts.

---

## 4. Phased Implementation Plan

### Phase 1 — Quran Share-as-Image Fixes (Quick Wins & Unblocking)
**Goal:** Resolve all three bugs reported in the existing Quran image sharing before extracting it to `core/`.

1. **Fix font family:**
   - Update `AppTextStyles.quranShareText` to use `fontFamily: AppFontsFamily.hafs` and `package: AppFontsFamily.quranLibraryPackage`, matching `AppTextStyles.fontQuranReadingW400Primary`.
   - *Edge case to verify:* when the user has downloaded QPC V4 fonts active inside `quran_library`, note whether `hafs` is still the right canonical Unicode font for plain-text share cards (since QPC V4 glyphs are page-encoded ligatures that require per-page glyph codes). Document this decision in `docs/decisions.md`.
2. **Fix line height:**
   - Replace `QuranShareKeys.textLineHeight = 2.0` with `AppConstants.lh18` (`1.8`).
   - Confirm both `AyahShareCard` and `AyahShareMeasurer` read the exact same constant so text height measurement matches rendered output pixel-for-pixel.
3. **Fix Surah name shaping & authentic calligraphy (fixes all 42 affected surahs + unifies all 114):**
   - **Primary fix:** Add `static const String surahName = 'surahName';` to `AppFontsFamily` (`lib/core/theme/fonts/app_fonts_family.dart`), and update `_SurahShareSection` in `AyahShareCard` to render `first.surahNumber.toString()` with `fontFamily: AppFontsFamily.surahName`, `package: AppFontsFamily.quranLibraryPackage` (matching `SurahHeaderWidget` inside `packages/quran_library`), sized and centered cleanly over `surahSvgBanner.svg`, with explicit `textDirection: TextDirection.rtl`.
   - **Defensive normalization helper:** Add a small utility (for any UI place that must display `surah.arabicName` in `Cairo`, such as tooltips, filenames, or copied text) that normalizes Uthmanic codepoints (`U+06E1` -> `U+0652` standard sukun, `U+0671` -> `U+0627` plain alef, or strips Uthmanic marks where appropriate) so fallback glyphs never break Arabic shaping anywhere in the app.
4. **Fix diacritics clarity & spacing in exported PNG:**
   - Once switched from `AmiriQuran` to `AppFontsFamily.hafs` with `AppConstants.lh18`, visually verify tashkeel (diacritics) on dense ayahs (both Light & Dark) for overlap/clumping and stroke contrast.
   - Evaluate bumping `defaultPixelRatio` from `1.0` to `2.0` (2160px wide) so thin diacritic strokes stay sharp and dark rather than appearing washed out or faint after PNG export / social compression.
5. **Wire multi-ayah selection (inside `AyahMenuDialog`):**
   - Add a **multi-select toggle** button directly inside `AyahMenuDialog` (calls `QuranCtrl.instance.setMultiSelectMode(true/false)`).
   - When active, tapping ayahs adds/removes them via `toggleAyahSelectionMulti`. Tapping Share exports all selected ayahs in Mushaf order and clears selection afterward.
   - Verify selection cleanup on exit/dispose so stale multi-select state never persists across sessions.
6. **Tests:**
   - Update `AyahShareMeasurer` / `AyahShareCard` tests to assert `hafs` font family, `surahName` header font with `surahNumber`, and `AppConstants.lh18`.
   - Test multi-ayah selection toggle & export ordering.

---

### Phase 2 — Extract Shared Image-Sharing Service into `lib/core/`
**Goal:** Create one reusable, feature-agnostic image-sharing foundation.

Proposed structure under `lib/core/`:
```text
lib/core/services/share/
  image_share_constants.dart       # Shared canvas bounds (1080x1920), MIME type, PNG extension, pixelRatio
  image_share_renderer.dart        # Captures GlobalKey (RepaintBoundary) -> Result<Uint8List>
  image_share_export_service.dart  # Abstract interface + SharePlusImageExportService (XFile.fromData, web-safe)
  image_share_layout_result.dart   # fitsFrame, fontSize, cardHeight, estimatedHeight, availableHeight
  image_share_measurer.dart        # Generic TextPainter auto-scale measurer (takes text, style builder, chromeHeight, bounds)
  image_share_theme_mode.dart      # Card-local light/dark enum (never mutates app ThemeMode)

lib/core/widgets/share/
  image_share_sheet.dart           # Reusable AppBottomSheet body: FittedBox preview, Light/Dark toggle, overflow warning, Share button
```

Key design details:
- `ImageShareSheet.show(...)` accepts a `cardBuilder(BuildContext context, {required double fontSize, required bool isDark})`, a `layout` measurement callback (or precomputed config), and a `fileName`.
- Errors surface as `ShareFailure` (or existing `Failure` subclass) via `AppToast.showError` — never raw exceptions or `SnackBar`.
- Migrate `lib/features/quran/` to consume the core service directly, deleting duplicated code from `features/quran/services/`.
- Add `ImageShareExportService` and `ImageShareRenderer` registration in `lib/core/di/service_locator.dart` if injected via DI (or clean constructor defaults matching current pattern).

---

### Phase 3 — Define & Build Share Card Styles per Feature
**Goal:** Lock visual design for each card type *before* wiring feature UI. All cards support **Light & Dark** toggles independently of the app theme, target `1080px` logical width with snug height capped at `1920px` (9:16 story cap), and auto-scale font size down to a readable minimum before showing an overflow warning.

| Card Type | Visual Identity | Elements Included | Typography & Colors |
|---|---|---|---|
| **1. Quran Card** (and **Quranic Adhkar**) | Authentic Mushaf look (borderless, calm, brand-free). | `surahSvgBanner.svg` + `surahNumber` rendered with `surahName` calligraphy font, `BasmallahWidget` / `istiadha` when applicable, ayah text with `﴿num﴾` delimiters. | `AppFontsFamily.hafs` (`quran_library`), `AppFontsFamily.surahName` for banner title, `AppConstants.lh18`, Mushaf light (`#FAF7F3` / `#000000`) & dark (`#1E1E1E` / `#FFFFFF`), tinted brand banner. |
| **2. Regular Adhkar Card** | Distinct from Quran (no surah banner). Clean, devotional, framed by subtle inner line/ornament matching Sana's palette. | **Dhikr text only** (per owner decision — no repetition/count badge on the card). | `AppFontsFamily.quran` (`AmiriQuran`) for dhikr body at `lh18`, Sana light/dark brand border & muted surface. |
| **3. Tasbih Card** | Shares the Regular Adhkar card layout (keeps visual unity & zero duplicate widgets). | **Tasbeeh text only** (per owner decision — no count/target badge on the card). | Same tokens as Regular Adhkar Card. |
| **4. Names of Allah Card** | Regal, centered specimen card highlighting the divine Name with unified Mushaf-style Quranic evidence. | Decorative top rule/accent, large `nameArabic` centerpiece, `shortMeaning` subtitle, and **Quranic evidence** rendered with the unified Quran banner (`surahSvgBanner.svg` + `surahName` font) and `hafs` text + `﴿ayah﴾` markers. | `AppFontsFamily.quran` / `Cairo` for Name & meaning, `AppFontsFamily.hafs` (`quran_library`) at `lh18` for Quranic evidence, Sana brand gold/green accents on matching light/dark background. |

**Unified Quranic Evidence Upgrade (Names of Allah + Shared Core Widget):**
1. **Shared core Quranic widgets (`lib/core/widgets/quran/`):**
   - Extract one reusable `QuranSurahBanner` (`surahSvgBanner.svg` tinted with brand color + `surahNumber.toString()` rendered in `AppFontsFamily.surahName`) and reuse it in **Quran Share Card**, **Adhkar Quranic items** (`AdhkarQuranHeader`), and **Names of Allah Quranic evidence**.
   - Ensure all Quranic text across Quran Share, Adhkar, and Names of Allah uses `AppFontsFamily.hafs` (`package: quran_library`) at `AppConstants.lh18`.
2. **Names of Allah data & UI (`features/names_of_allah/`):**
   - Currently `NameEvidenceModel` holds only `text` + `source` strings and `NameDetailEvidenceSection` renders them with `fontQuran24W400Primary` (`AmiriQuran`, no banner, no ayah-end markers).
   - Extend `NameEvidenceModel` (and `assets/json/names_of_allah/asma_allah_alhusna.json` with owner approval, or parse/enrich cleanly) with optional structured fields: `surahNumber` (`int?`), `ayahStart` (`int?`), `ayahEnd` (`int?`), keeping `source` as a fallback when unstructured.
   - Update `NameDetailEvidenceSection` (when `isQuran == true`) to render the unified `QuranSurahBanner`, `hafs` ayah text at `lh18`, and `﴿num﴾` ayah-end markers — identical in visual language to Adhkar Quranic items!
   - *(Approved by owner: structured schema update to `assets/json/names_of_allah/asma_allah_alhusna.json` is approved.)*

**Feature UI Wiring:**
1. **Adhkar Reader (`AdhkarReaderItem`):**
   - Add a **Share as Image** `AdhkarCounterAction` next to Copy in the counter overflow menu.
   - If `item.type == AzkarItemType.quran`, build the Quran card (reusing `AdhkarQuranHeader` / `AdhkarQuranPrefix` data).
   - Otherwise, build the Regular Adhkar card.
2. **Tasbih (`TasbeehItemCard`):**
   - Add **Copy** (`copyTextToClipboard` + confirmation toast) and **Share as Image** actions to the counter overflow menu.
3. **Names of Allah (`NameDetailSheet`):**
   - Extend `AppSheetHeader` and `AppBottomSheet.show` with an optional `trailingActions: List<Widget>?` parameter (keeping existing `saveText`/`onSave` intact for form sheets).
   - In `NameDetailSheet.show`, pass two header icon buttons:
     - **Copy** (`AppIcons.copy`): copies formatted Name + meaning (+ explanation if desired) via `copyTextToClipboard` with `AppToast`.
     - **Share as Image** (`AppIcons.share`): opens `ImageShareSheet` with the Names of Allah card.

---

### Phase 4 — Unified Ascending Counters & Realistic Limit
**Goal:** One consistent counting language across both Adhkar Reader and Tasbih.

1. **Digit-based `AdhkarLimits.countCap` (LOCKED: 6 digits = `999,999`):**
   - Replace `999,999,999` (~1 billion) with **`999,999`** (6 digits, owner-locked).
   - `TasbeehValidators.targetMaxDigits` is derived automatically from `AdhkarLimits.countCap`.
   - Update validation l10n messages referencing the cap if needed.
   - Handle migration gracefully: if any persisted saved tasbeeh/goal exceeds the new cap, clamp on read (without crashing or deleting user data).
2. **Unify direction to ascending (count-up):**
   - Update `AdhkarCounterRing` to always display `count` increasing (`0 -> 1 -> 2 -> ... -> target`).
   - Update `AdhkarCounterTap` accessibility semantics to announce ascending progress (`current` of `target`, or free `current`).
   - Remove the countdown branch `(targetCount - count)`.
3. **Unified `current / target` display format inside a Capsule / Pill counter:**
   - Convert the counter container shape from a tight circle to a **horizontal capsule / pill** (`RoundedRectangleBorder` / stadium shape with `BoxConstraints(minWidth, minHeight)`) so multi-digit values always fit comfortably with zero crowding or clipping.
   - Build a shared `CounterFractionText` widget that renders:
     - `currentCount` in primary/brand color (`context.colors.textBrand`).
     - `/` and `targetCount` in secondary color (`context.colors.textSecondary`).
   - For **open-ended (no-target) items** (`target == null`), render **`currentCount / ∞`** (e.g., **`٤٢ / ∞`**) — never `countCap` / `1 مليار`.
   - Ensure capsule scales cleanly at `textScaler: 2.0` and keeps >= 48dp tap target.
   - When `isComplete` (`count >= target`): show completion visual feedback cleanly without hiding the achieved count if counting continues above target.
4. **Update Tasbih home card (`TasbeehDotRing`):**
   - Align its internal number format with the same unified `current / target` (and `current / ∞`) style.

---

### Phase 5 — Tasbih Initial State Polish
**Goal:** Remove unnecessary animation from the 3 preset suggestions.

1. Add `final bool showUnderline;` (default `true`) to `AppTextButton` (`lib/core/widgets/controls/app_text_button.dart`).
   - When `showUnderline` is `false`, render `content` directly without wrapping in `AppUnderlineSweep`.
2. In `TasbeehPresetChips._PresetChip` (`lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_preset_chips.dart`), pass `showUnderline: false`.
3. Keep `TasbeehSavedCard` and all other `AppTextButton` call sites unchanged.

---

### Phase 6 — Bottom Sheet & AppBar Header Audit / Cleanup
**Goal:** Eliminate redundant or dynamic item-name headers across all bottom sheets (`AppBottomSheet.show`, 18 sites audited) and `AppTopBar` (5 sites audited).

**Findings from full codebase audit:**

| Sheet / View | File | Current Header | Issue | Proposed Header |
|---|---|---|---|---|
| `NameDetailSheet` | `lib/features/names_of_allah/presentation/widgets/detail/name_detail_sheet.dart:34` | `item.nameArabic` | Duplicates `NameDetailHeroCard` immediately below | Generic l10n title (e.g., `تفاصيل الاسم`) |
| `TasbeehItemActionsSheet` | `lib/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_item_actions_sheet.dart:22` | `itemText` | Puts raw/truncated tasbeeh text in action-sheet header | `context.l10n.adhkarOptions` |
| `EditorItemActionsSheet` | `lib/features/adhkar/presentation/widgets/editor/editor_item_actions_sheet.dart:22` | `itemText` | Puts raw/truncated dhikr text in action-sheet header | `context.l10n.adhkarOptions` |
| `AdhkarCategoryActionsSheet` | `lib/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_category_actions_sheet.dart:36` | `categoryTitle` | Uses dynamic category name in action-sheet header | `context.l10n.adhkarOptions` |

**Verified clean (no change needed):**
- Remaining **14** `AppBottomSheet.show` call sites already use generic l10n titles (`tasbeehList`, `adhkarOptions`, `zikrFormCreateTitle`, `reminderSheetTitle`, `adhkarSettingsTitle`, `tasbeehReminderLabel`, `quranTasmee`, `quranShareSheetTitle`).
- All **5** `AppTopBar` call sites are clean (`categoryEditorCreateTitle` / `categoryEditorEditTitle`, `tasbeehTitle`, `namesOfAllahTitle`, `qiblaHeader`; `AdhkarReaderView` shows `state.categoryTitle` which is appropriate as a screen title and not duplicated by a hero card inside the body).

---

### Phase 7 — Quality Assurance, Verification & Documentation
- **Unit tests:**
  - `ImageShareMeasurer` (auto-scale fit, overflow rejection, `lh18` & `hafs` constants).
  - `ImageShareRenderer` & `SharePlusImageExportService` (success + failure mapping).
  - `TasbeehValidators` & `AdhkarLimits.countCap` boundary tests (new cap, 0, negative, null target).
  - Counter migration/clamping for persisted values above new cap.
- **Widget tests:**
  - `AdhkarCounterRing` & `TasbeehDotRing`: ascending count, `current / target` dual-color rendering, null target never showing cap, large digits fitting cleanly, `textScaler: 2.0`.
  - `TasbeehPresetChips`: verify no `AppUnderlineSweep` inside the 3 preset chips.
  - `ImageShareSheet` + each card style (Quran, Quranic Adhkar, Regular Adhkar, Tasbih, Names of Allah): Light & Dark modes, overflow warning, no-needless-scroll (`extentAfter == 0` when fitting).
  - `NameDetailSheet`: verify Copy & Share icons exist in header with >= 48x48 tap targets and labels.
- **Static checks:** `dart format .`, `flutter analyze` (zero warnings), `flutter test`.
- **Docs & screenshots:**
  - Record decisions in `docs/decisions.md` (new `countCap`, `hafs` vs QPC V4 share card note, unified ascending counter convention).
  - Request Light/Dark screenshots for updated counters, Tasbih initial state, and all 4 share card styles.
  - Update affected feature READMEs and `status.md`.

---

## 5. Locked Decisions Summary

| # | Topic | Decision |
|---|---|---|
| Q1 | Counter limit (digit-based) | **6 digits → `999,999`** (LOCKED). |
| Q2 | No-target (`target == null`) display | **`current / ∞`** (e.g., `٤٢ / ∞`). |
| Q3 | Multi-ayah selection UX | Toggle button **inside `AyahMenuDialog`**. |
| Q4 | Regular Adhkar & Tasbih share card | **Text only** (no count/target badge). |
| Q5 | Names of Allah share card + evidence | **`nameArabic` + `shortMeaning` + Quranic evidence**, unified to the authentic Mushaf pattern (`surahSvgBanner.svg` + `surahName` + `hafs` at `lh18` + `﴿num﴾`) in both `NameDetailSheet` and share card. `asma_allah_alhusna.json` schema update **approved**. |
| Q6 | Counter shape | **Capsule / Pill** to hold `current / target` and `current / ∞` cleanly. |
