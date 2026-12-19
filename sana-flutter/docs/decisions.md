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
2026-12-19 | Tasbih daily goal + stats (today, best day, streak) stored locally in Hive; `SavedTasbeeh` schema change approved; goal is global across all tasbeeh items | Cloud sync / per-item daily goals | Developer reopened the 2026-12-16 "Statistics and streaks — Out" item during tasbih requirements
2026-12-19 | Reset asks for confirmation in both the Adhkar reading counter and the Tasbih counter | Immediate reset with no confirmation (Adhkar spec Part 2) | Developer decision during tasbih requirements (`C-14`); overrides Adhkar spec Part 2
2026-12-19 | No share sheet and no `share_plus` package for Tasbih | System share sheet via share_plus | Developer does not want sharing in this scope
2026-12-19 | Tasbih opt-in daily reminder notification (switch off by default until permission; auto-enables on opening the tasbih screen once permission is granted — from adhkar reminders or the tasbih sheet — with no extra setup, manual off stays off; daily at a user-chosen time, default 12:00 noon, even if today's goal is reached; one follow-up ~2h later the same day if the user does not open the app; tap opens the tasbih screen; generic wording, first «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك» and follow-up «وردك مش هياخد ٣ دقايق — كمّل سبحتك»; no weekday picker) reusing the existing notifications stack and adhkar reminder permission bottom sheet | New notification package or duplicated permission logic; separate weekday schedule; extra onboarding/setup steps; 4-hour follow-up | Developer decision during tasbih requirements (`C-16`); `flutter_local_notifications` and the shared notification service already exist; the in-app welcome-back message (`C-03`) was dropped
2026-12-19 | Reading counter above a completed target keeps the completion check visible but faded and overlays the actual count (compact above 1,000; full value for screen readers) | Keeping the check without the count / blocking above-target taps | Developer request during P0 app verification so above-target counting is visibly clear; stale unused `AppSpacing.adhkarCountCap = 9999` removed at the same time
