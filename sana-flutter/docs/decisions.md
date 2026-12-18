# Decision log

Format: date | decision | alternatives rejected | reason

2026-12-14 | No backend for v1; HTTP client deferred | Dio or a hosted backend now | Owner has not decided yet
2026-12-14 | Manual JSON models; no build_runner/json_serializable/freezed | Code generation | Simplicity for v1
2026-12-14 | Hive via HiveLocalStorage behind the LocalStorage abstraction | In-memory storage only | Owner choice; theme choice survives restarts
2026-12-14 | Light and dark themes with ThemeCubit defaulting to system | Single theme or no theme cubit | Owner choice
2026-12-14 | Arabic only for v1 (default ar, RTL); no LocaleCubit | Arabic plus English with manual switching | Only one locale ships in the intake
2026-12-14 | Single app-layer GoRouter; every route carries a path and name pair | Per-feature routers | Owner choice; simplicity
2026-12-14 | Web is a local-only gitignored debug platform | Ship web | Faster local checks; web is never shipped
2026-12-14 | Launcher icon and splash are light/dark pairs with the Android 12 splash block | Single icon and splash | Preserved brand sources provide light and dark sets; the dark scaffold is black
2026-12-14 | Guarded release signing from local android/key.properties; keystore outside the repo; version 1.0.0+6 | Debug signing for release | Store continuity; versionCode must exceed published release 5
2026-12-14 | pubspec.lock and gen-l10n output are committed; other generated output is ignored | Ignore all generated output | Reproducible builds without diff noise
2026-12-16 | just_audio for bundled adhkar playback (asset playlist, auto-continue) | Native MediaPlayer bridge | Flutter Favorite, verified publisher; +1.59 MB on the release AAB measured and accepted by the owner
2026-12-16 | solar_icons_flutter + flutter_islamic_icons for the adhkar icon set | Hand-picking Material icons | Mirrors the old app's icon set; +0.97 MB on the release AAB measured and accepted by the owner
2026-12-16 | skeletonizer behind AppSkeleton for loading shimmer | Hand-built shimmer bones | The old app's proven approach: the real widget renders as bones with no parallel tree
2026-12-18 | geolocator (^14.2.0), sensors_plus (^7.1.1), permission_handler (^13.1.1) for LocationService and Qibla compass | Native platform channels | Standard Flutter plugins verified on pub.dev; shared LocationService reusable for PrayerTimes/Adhan
