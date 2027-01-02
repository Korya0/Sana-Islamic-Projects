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

## Features

<details>
<summary><strong>Qibla — Feature Summary</strong></summary>

- **Offline bearing calculation:** Computes the Qibla direction locally from GPS coordinates using spherical trigonometry (no network call).
- **Sensor fusion & tilt compensation:** Combines magnetometer, accelerometer (tilt check at `25°`), and gyroscope-assisted smoothing with throttled sensor emits (`33ms`) for a smooth, responsive dial.
- **Live Arabic guidance & haptics:** Prioritizes facing (`±3°`), low magnetic accuracy, not flat, waiting for heading, then turn right/left with remaining degrees and double-haptic feedback.
- **Custom permission & recovery flows:** Dedicated screens for rationale, denied (with open-settings guidance), location unavailable, and unsupported devices (no magnetometer).
- **Battery-friendly lifecycle:** Delays sensor/location stream cancellation for 3 seconds after backgrounding (so quick notification-shade pull/return keeps the compass active) and reattaches streams on resume without resetting to loading when possible.
- **Accessibility & theme:** Arabic RTL layout, light/dark token themes, semantic dial label, reduce-motion support (including Lottie check), and support for large text scaling.

</details>

<details>
<summary><strong>Names of Allah — Feature Summary</strong></summary>

- **Offline browsing and search:** Explore the 99 Names of Allah and search them in Arabic.
- **Detailed bottom sheet:** Read each name's meaning, explanation, Quranic verses (with surah banner and ornate Hafs ayah-end marker), Hadith evidence, scholarly statements, and related names (display-only chips) in a scrollable bottom sheet.
- **Accessibility & theme:** Arabic RTL layout and light/dark theme support.
- **Feature documentation:** [README](docs/modules/features/names-of-allah/README.md)

</details>

## Screenshots

![Native splash and launcher icon in light and dark](screenshots/native/sana-showcase-all.png)

![Qibla preview - Facing, Turn Right, and Location Permission in light and dark](screenshots/qibla/qibla-preview.png)

Full Qibla showcase (11 states, light and dark): [Qibla README](docs/modules/features/qibla/README.md#screenshots)

![Names of Allah preview - list, search, and details](screenshots/asma/asma-preview.png)

Full Names of Allah showcase (6 states, light and dark): [Names of Allah README](docs/modules/features/names-of-allah/README.md#screenshots)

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
