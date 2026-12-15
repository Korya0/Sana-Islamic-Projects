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

## Screenshots

Organized per feature during documentation closing (developer-captured; replace, never accumulate stale images). Add a feature's row only when its files exist under `screenshots/<feature>/`, named `<screen>_<state>_<light|dark>.png`. Display rule: captures are shown as one composed showcase sheet (framed sections, light/dark side by side with a divider, caption under each image):

![Native splash and launcher icon, light and dark](screenshots/native/sana-showcase.png)

| Feature | Light | Dark |
|---|---|---|
| home | `screenshots/home/home_default_light.png` | `screenshots/home/home_default_dark.png` |

Full gallery: `screenshots/home/README.md`
