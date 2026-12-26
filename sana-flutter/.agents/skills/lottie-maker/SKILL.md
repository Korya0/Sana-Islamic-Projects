---
name: lottie-maker
description: Use when asked to create, edit, shrink or crop a Lottie animation (.json / .lottie) for use in an app, including "make an animation like this one".
---

# Lottie maker

## Create
1. Settle: what moves, duration, colors, loop or play once. If a reference file is given, read it and match its style, timing and easing.
2. Generate the JSON with a short Python script (not by hand): top-level v, fr, ip, op, w, h, assets, layers.
3. Use shape layers only (ty 4): paths, ellipses, rects, fill, stroke, trim paths. No images, expressions, effects or text layers, so it plays the same on Android, iOS, Flutter and web.
4. Ease keyframes (`o`/`i` handles); stagger elements. Keep every layer inside `ip..op`.
5. A loop must start and end in the same visual state.

## Optimize (always, last step)
    pip install rlottie-python pillow
    python scripts/optimize.py anim.json out/ [--pad 1] [--keep-names]
It crops the canvas to the union of all frames, drops layers never shown, minifies, writes `.min.json` and `.lottie`, and compares frames with the source.
- `--keep-names` if the app recolors layers at runtime.
- `--no-crop` if the empty space is intentional (alignment with other assets).

## Check before delivering
- Open the preview PNG and look at it.
- `verify` should be about 0%. If above 0.5%, inspect before delivering.
- Report canvas size and file size before and after, and say which format to use.
- The check uses rlottie; ask the user to test once in the app's own player.
