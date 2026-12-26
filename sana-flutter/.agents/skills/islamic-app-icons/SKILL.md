---
name: islamic-app-icons
description: Creates SVG icons for the user's Islamic app in its single-color layered style (flat shapes, rounded details, depth through opacity). Use whenever they ask for an icon, أيقونة, ايقونه, svg or a new item for the app, or to restyle an image to match the app theme, even if they don't mention the style.
---

# أيقونات التطبيق

Study `assets/reference.svg` (rolled prayer rug) first. Every new icon should look like it belongs beside it. Reply in the user's language (Egyptian Arabic).

## Style
- Transparent background, no background rect.
- Every visible part uses `currentColor` (the user tints icons for dark and light mode), so the app can tint it. No hex colors, gradients, filters, masks or `<text>`.
- Depth comes from opacity: 1 for outlines and key details, 0.6 for secondary parts, 0.3 for large bodies, 0.15 for a curved shine layer.
- Flat front view, geometric shapes, round joins and soft corners, Islamic motifs (arch, dome, 8-point star).
- No empty space around the art: the viewBox hugs the drawing on all four sides, so the rendered size is the real size. Do not pad to force a square; the app keeps the aspect ratio.
- Main strokes 10 units or more so they survive small sizes. Simplify tiny details.

## Arabic text
Convert it to paths (HarfBuzz shaping + fontTools, a font such as Amiri Bold) and merge overlapping contours with skia-pathops, otherwise letters show holes. Never hand-draw Arabic letters.

## Workflow
1. If the user sends a reference image, follow its shape but apply this style.
2. Write one `.svg` per icon, named in English kebab-case.
3. Run `python scripts/optimize.py file.svg` (crops and compresses).
4. Run `python scripts/preview.py file.svg` and check the PNGs: large and 48px, dark and light.
5. Deliver ready-to-use files: no `width`/`height`, no editor metadata, nothing left for the user to fix.
6. For several icons, make 2-3 as a sample first, then the rest after approval.
