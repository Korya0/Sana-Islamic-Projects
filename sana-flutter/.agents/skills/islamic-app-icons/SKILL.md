---
name: islamic-app-icons
description: Creates SVG icons for the user's Islamic app in its bold solid rounded glyph style (matching kaaba.svg and mosque.svg: clean geometric silhouettes, negative-space cutouts, single currentColor fill). Use whenever they ask for an icon, أيقونة, ايقونه, svg or a new item for the app, or to restyle an icon to match the app theme.
---

# أيقونات التطبيق

Study `assets/reference-kaaba.svg` and `assets/reference-mosque.svg` first. Every icon must look like it belongs in the exact same set as those two. Reply in the user's language (Egyptian Arabic).

## Style (Solid Rounded Glyph — Flaticon UIcons-style)
Match the exact geometry of `assets/reference-kaaba.svg` and `assets/reference-mosque.svg`:
- **Single-color solid silhouette**: One unified `currentColor` fill (no hex colors, no gradients, no filters, no masks, no `<text>`). The app tints the whole glyph for light and dark mode.
- **Negative-space cutouts, not thin outlines**: Form internal details (doors, bands, arches, straps, calligraphy) by cutting clean rounded gaps out of the solid shape (`fill-rule="evenodd"` or compound paths). Do **not** use layered `fill-opacity` shines or thin outlined strokes unless the user explicitly asks to keep an existing icon's layered look.
- **Canonical grid**: Draw on a `24×24` coordinate space so proportions and visual weight match `kaaba.svg` and `mosque.svg`.
- **Exact rounded geometry (measured from `kaaba.svg` & `mosque.svg`)**:
  - **Outer corners**: generous, soft pill-like rounding — radius **`1.5`–`3.5`** units in `24×24` space (e.g. star tips/valleys `r ≈ 1.5–1.65`, base corners `r = 2.0–3.5`). Never sharp `0°` needle points or tiny `r < 1` corners.
  - **Internal cutout gaps**: **`1.2`–`1.6`** units wide with rounded ends (never hairline `< 1.0` slits that vanish at `24px`).
  - **Visual balance**: chunky, confident mass filling ~85–95% of the `24×24` box; centered & symmetric.
- **No empty space around the art**: `viewBox` hugs the drawing on all four sides (`scripts/optimize.py`). No `width`/`height`, no editor/C2PA metadata.

## Arabic text
Keep real shaped Arabic calligraphy (HarfBuzz shaping + fontTools, e.g. Amiri Bold, merged with skia-pathops, or from an existing verified icon path) as a negative-space cutout (`fill-rule="evenodd"`). Keep diacritics (shadda / dagger alif) compact and balanced so they do not overwhelm the word. Never hand-draw Arabic letters.

## Workflow
1. Check `assets/reference-kaaba.svg` and `assets/reference-mosque.svg` for visual weight and corner softness.
2. If modifying an existing icon the user likes, keep its silhouette and only refine details/gaps to match the system.
3. Write one `.svg` per icon, named in English kebab-case.
4. Run `python scripts/optimize.py file.svg` (crops `viewBox`, enforces `currentColor`, strips metadata, minifies).
5. Run `python scripts/preview.py file.svg` and inspect the PNGs in dark and light mode at large, `48px`, and `24px`.
6. Deliver ready-to-use files with no `width`/`height` and no leftover metadata.
