<div align="center">

<img src="https://readme-typing-svg.herokuapp.com/?font=Almarai&weight=800&size=50&center=true&vCenter=true&width=500&height=100&duration=4000&color=D4AF37&lines=%D8%B3%D9%8E%D9%80%D9%86%D9%8E%D9%80%D8%A7" alt="سَـنَـا"/>

<h3>A simple and clear modern Islamic companion.</h3>

<p>
  <img src="https://img.shields.io/badge/Flutter-18624B?style=for-the-badge&logoColor=D4AF37" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-18624B?style=for-the-badge&logoColor=D4AF37" alt="Dart"/>
</p>

</div>

# سَـنَـا

## Tech Stack

- **Framework**: Flutter (pinned version in `.agents/standards/project.md`)
- **Language**: Dart
- **State**: Cubit (flutter_bloc) with sealed states, including `ThemeCubit`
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

Planned v1 scope (docs added per feature at closing): Quran · Tasmee · Khatmah ·
Adhkar · Tasbih · Qibla · SalatAlaNabi · IslamicLibrary · PrayerTimes · Adhan · Zakat

## Screenshots

Organized per feature (developer-captured; replace, never accumulate stale images).
A feature's row appears only when its files exist under `screenshots/<feature>/`:

| Feature | Light | Dark |
|---|---|---|
| Home (placeholder) | `screenshots/home/home_default_light.png` | `screenshots/home/home_default_dark.png` |

Full gallery: [`screenshots/home/README.md`](screenshots/home/README.md)
