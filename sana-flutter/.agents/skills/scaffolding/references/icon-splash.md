# App Icon & Native Splash

Brand assets are generated from a small set of source images. Ask for each image once, at exact specs; never request near-duplicate images the tooling can reuse.

## Intake questions (ask before generating)

1. Icon modes: **single** (recommended default) or **light/dark pair**?
2. Splash modes: **single** or **light/dark pair**? (Pair is justified when the splash background flips drastically, e.g. white ↔ black.)
3. Android 13 themed (monochrome) icon wanted? (Needs a single-colour silhouette source.)
4. Notifications planned in v1? (If yes, see the notification module below; if no, skip it entirely.)
5. Which shipped platforms get brand assets? Shipped platforms get committed assets; a local-only debug platform (e.g. web) may still generate its assets locally for debug runs, but they stay gitignored and are never shipped.

## Source images to request (no duplicates)

| Image | Spec | Notes |
|---|---|---|
| `assets/native/app_icon.png` | 1024×1024 PNG, opaque, sRGB | The one icon source for every density/platform size |
| `assets/native/icon_foreground.png` | 1024×1024 PNG with transparency (432×432 minimum at 4×) | Adaptive-icon glyph only; artwork inside the central safe zone (tooling insets 16% by default). Background is a color, not an image |
| `assets/native/splash.png` / `splash_dark.png` | 1152×1152 branded logo (transparent or brand background) | Only the dark variant is extra, and only when splash pair mode was chosen. Sources may already be named `splash_light.png`/`splash_dark.png` — point the pubspec `image`/`image_dark` paths at the actual files instead of duplicating them |
| `assets/native/icon_monochrome.png` | 1024×1024 single-colour silhouette (alpha shape) | Only for Android 13 themed icons; can reuse the foreground alpha shape |

Reuse rule: the notification **large** icon reuses the adaptive foreground (light/dark files if pair mode). Never ask for a separate large-icon image.

## Packages (dev dependencies, verify on pub.dev at generation time)

- `flutter_launcher_icons` — generates Android mipmaps + adaptive icons, iOS app icon set, web icons (only for shipped platforms)
- `flutter_native_splash` — generates Android splash drawables (pre-12 and 12+), iOS launch screen, web splash (only for shipped platforms)

## Configuration rules

- Colors come from theme tokens, not invented hex: adaptive background = light scaffold token; splash `color` = light scaffold, `color_dark` = dark scaffold; Android 12 `icon_background_color[_dark]` match those backgrounds. Hex placeholders in the brand-assets template INCLUDE the leading '#' (e.g. `#F5F6F8`) — the generators reject bare hex without it.
- Android adaptive icon requires both `adaptive_icon_background` and `adaptive_icon_foreground`; set `min_sdk_android` to the project minSdk; `remove_alpha_ios: true` when iOS ships.
- Android 12+ splash is a separate system surface: the package's `android_12` block (image + icon background, light and dark) controls the circle-masked icon on `windowSplashScreenBackground`. Always configure it when `minSdk >= 26` devices on Android 12+ are in scope — which is always.
- Pair mode for the **launcher icon** is a manual post-step (proven procedure): (1) run the generator with the light config; (2) run it again with a temporary config file (`dart run flutter_launcher_icons -f <dark>.yaml`) pointing image/adaptive/monochrome at the dark sources; (3) move the generated density PNGs to `mipmap-night-<density>/ic_launcher.png` and rename the generated foreground/monochrome drawables to `*_dark.png` in their drawable-density folders; (4) re-run the default config to restore the light set and delete the temp config; (5) hand-write `mipmap-night-anydpi-v26/ic_launcher.xml` referencing `@color/ic_launcher_background_dark`, `@drawable/ic_launcher_foreground_dark`, and `@drawable/ic_launcher_monochrome_dark`, and add the dark background color to `values/colors.xml`; (6) verify on a dark-mode device/emulator that the night-qualified set is selected. Never ship unused `*_dark.xml` files in the light folder — nothing references them.
- iOS dark launch: provide dark-variant launch assets via trait variations; web (when shipped) uses the same single source for 192/512/maskable icons plus token theme/background colors in the manifest.
- Generated platform resources (mipmaps, launch storyboards, drawables, styles) **are committed** — they are shipped assets, exempt from the generated-files rule. Source images in `assets/native/` are committed too.

## Notification icon module (only when a notifications feature is planned)

- Small icon: **one** monochrome alpha-only silhouette (system tints it per mode; light/dark duplicates would be identical waste).
- Large icon: reuse the adaptive foreground files (pair only in pair mode).
- Never generate these at scaffold time when no notification feature exists; the notifications feature adds them with its dependency.

## Commands

```bash
dart pub add dev:flutter_launcher_icons
dart pub add dev:flutter_native_splash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Verification

- Build release and confirm the launcher icon (adaptive shape masks: circle/squircle) on a real device or emulator.
- Android 12+: cold-start splash shows the icon circle on the token background in light **and** dark system modes; pre-12: centered splash image on the token color.
- iOS (if shipped): launch screen matches splash token colors in both modes.
- Web (if shipped): 192/512/maskable icons and manifest colors render from the same source.
- Screenshot list gains icon/splash captures per mode (developer-captured).
