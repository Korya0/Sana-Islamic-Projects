# Quran Ayah Share (Single Image) — Specification

> **Status:** In Progress (Branch: `feature/quran-ayah-share`, Worktree: `C:\Sana-Islamic-Projects-quran-share`)
> **Owner-approved plan:** `quran_ayah_share_plan.md`

## Summary
Add a **"مشاركة"** (Share as Image) icon+label action directly next to the Copy button inside `AyahMenuDialog`. Tapping it opens an `AppBottomSheet` previewing a **single** high-resolution PNG card containing either the currently multi-selected ayahs (sorted in Mushaf order, deduplicated) or the single tapped ayah. Users can toggle the card background between **Light** and **Dark** matching `quran_library`'s authentic Mushaf styling. Overflow is prevented via `TextPainter` layout measurement (auto-scaling down to a readable minimum font size; disabling share with a clear message if content still exceeds the single frame).

## Decisions Locked
- **Location:** Inside `lib/features/quran/` (no cross-feature imports).
- **No bottom selection bar:** Uses existing `AyahMenuDialog` toolbar directly.
- **Single image only:** No multi-page splitting or page counters.
- **Smart measurement:** Height budget measured via `TextPainter` (`maxFontSize` → `minFontSize`), never overflow/clip.
- **Authentic package visuals:** Reuse `packages/quran_library/assets/svg/surahSvgBanner.svg`, `surahSvgBannerDark.svg`, and `BasmallahWidget`, plus Sana logo (`AppAssets.logoLight` / `AppAssets.logoDark`).
- **Package separation:** `packages/quran_library` exposes only Quran selection data and the optional share button/callback. No `share_plus`, Sana colors, or Sana branding inside `packages/quran_library`.
- **Web-safe export:** Use `XFile.fromData` / `SharePlus.instance.share(ShareParams(...))` (avoiding unguarded `dart:io`).

## Acceptance Criteria
1. `AyahMenuDialog` displays the Share icon+label button right next to Copy when `showShareButton` is true and `onSharePressed` is provided.
2. Tapping Share closes the ayah menu and opens `AyahShareSheet` with:
   - All ayahs in `QuranCtrl.instance.selectedAyahsByUnequeNumber` if multi-select contains items, otherwise the tapped `AyahModel`.
   - Ayahs sorted by Mushaf order (`surahNumber`, then `ayahNumber`), deduplicated.
3. Users can toggle **Light / Dark** inside the sheet without modifying the app theme.
4. `AyahShareMeasurer` computes the largest font size in `[minFontSize, maxFontSize]` that fits the card's fixed content height budget (`1080 × 1350`).
5. When the text does **not** fit even at `minFontSize`, the sheet shows a clear localized message and disables the Share button (no overflow, no clipping).
6. When it fits, tapping Share captures the `RepaintBoundary` as PNG and invokes `SharePlus`.
7. Errors during capture or sharing surface via `AppToast.showError` (never raw exceptions or `SnackBar`).
8. All visible text uses `AppTextStyles` and `l10n`. Zero warnings from `flutter analyze`.

## Verification Plan
- Unit tests: `AyahShareSorter`, `AyahShareMeasurer`, `AyahShareCubit`.
- Widget tests: `AyahShareCard`, `AyahShareSheet` (light/dark, `textScaler: 2.0`, overflow rejection, no-needless-scroll).
- Existing `test/features/quran/` suite continues to pass.
- Manual check on Android device (separate step after review).
