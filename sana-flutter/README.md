<!-- README theme: derive every color from the app theme tokens (intake palette):
     typing header = brand primary, badges = secondary background + brand primary logo.
     Never introduce colors outside the app palette. -->
<div align="center">

<img src="https://readme-typing-svg.herokuapp.com/?font=Almarai&weight=800&size=50&center=true&vCenter=true&width=500&height=100&duration=4000&color=2E7D32&lines=%D8%B3%D9%8E%D9%80%D9%86%D9%8E%D9%80%D8%A7" alt="سَـنَـا"/>

<h3>Islamic companion app — Quran, Adhkar, prayer times and more</h3>

<p>
  <img src="https://img.shields.io/badge/Flutter-246B3B?style=for-the-badge&logoColor=2E7D32" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-246B3B?style=for-the-badge&logoColor=2E7D32" alt="Dart"/>
</p>

</div>

# سَـنَـا

## Tech Stack

- **Framework**: Flutter (pinned version in `.agents/standards/project.md`)
- **Language**: Dart
- **State**: Cubit (flutter_bloc) with sealed states
- **DI**: GetIt (one container, `lib/core/di/`)
- **Routing**: go_router (single app-layer router, `lib/core/router/`)
- **Localization**: gen-l10n (arb files in `lib/core/l10n/`)

## Getting Started

```bash
flutter pub get
flutter run
```

Quality gates: `dart format .` · `flutter analyze` (zero warnings) · `flutter test`

## Documentation

- Project rules and decisions: `.agents/standards/project.md`
- Feature docs: `docs/modules/features/<feature>/README.md`
- Module index: `docs/modules/README.md`
- Screenshots: `screenshots/<feature>/`

## Features

<!-- One row per shipped feature: name, one-line description, link to its feature README. -->
<!-- Populate only when the feature closes; never link to files that do not exist yet. -->

| Feature | Description | Docs |
|---|---|---|
| **Qibla** | Offline-first Qibla compass with tilt compensation, gyroscope fusion, live Arabic guidance, and custom permission flows. | [README](docs/modules/features/qibla/README.md) |

<details>
<summary><strong>Qibla — Feature Summary</strong></summary>

- **Offline bearing calculation:** Computes the Qibla direction locally from GPS coordinates using spherical trigonometry (no network call).
- **Sensor fusion & tilt compensation:** Combines magnetometer, accelerometer (tilt check at `25°`), and throttled gyroscope fusion (`33ms`) for a smooth, responsive dial.
- **Live Arabic guidance & haptics:** Prioritizes facing (`±3°`), low magnetic accuracy, not flat, waiting for heading, then turn right/left with remaining degrees and double-haptic feedback.
- **Custom permission & recovery flows:** Dedicated screens for rationale, denied (with open-settings guidance), location unavailable, and unsupported devices (no magnetometer).
- **Battery-friendly lifecycle:** Cancels sensor and location streams when backgrounded and silently reattaches them on resume without resetting to loading.
- **Accessibility & theme:** Arabic RTL layout, light/dark token themes, semantic dial label, reduce-motion support (including Lottie check), verified up to `2.0x` text scale.
- **Verified:** `flutter analyze` clean, `59/59` unit & widget tests passing, real-device integration test and `--profile` trace captured on `SM A226B` (Android 13).

</details>

## Screenshots

Organized per feature during documentation closing (developer-captured; replace, never accumulate stale images). Add a feature's row only when its files exist under `screenshots/<feature>/`, named `<screen>_<state>_<light|dark>.png`. Display rule: captures are shown as one composed showcase sheet (framed sections, light/dark side by side with a divider, caption under each image):

![Native splash and launcher icon, light and dark](screenshots/native/sana-showcase.png)

![Qibla preview — Facing, Turn Right, and Location Permission in light and dark](screenshots/qibla/qibla-preview.png)

Full Qibla showcase (11 states, light and dark): [Qibla README](docs/modules/features/qibla/README.md#screenshots)

| Feature | Light | Dark |
|---|---|---|
| home | `screenshots/home/home_default_light.png` | `screenshots/home/home_default_dark.png` |

Full gallery: `screenshots/home/README.md`
