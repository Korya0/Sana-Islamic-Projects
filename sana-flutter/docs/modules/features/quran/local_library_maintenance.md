# Local Quran Library Maintenance

The app uses a vendored copy of `quran_library` in `packages/quran_library`
instead of the hosted dependency. The package metadata currently tracks
`quran_library` `5.0.1`
([upstream repository](https://github.com/alheekmahlib/quran_library)).
The root `pubspec.yaml` must keep pointing to the local path dependency
(`path: packages/quran_library`).

## Rules for Future Changes
1. **Import only the barrel:** Host app code only imports
   `package:quran_library/quran_library.dart`. Do not import `lib/src/...`
   files directly from `lib/`.
2. **Record every patch here:** Whenever a file inside `packages/quran_library`
   is modified, added, or removed for this app, add a bullet under
   **Intentional Local Changes** with the exact file path, what changed, and
   why.
3. **Never replace wholesale:** When upgrading to a newer upstream release,
   merge upstream changes into `packages/quran_library` and re-apply every
   change listed below.
4. **Keep `LICENSE` and `NOTICE` intact.**

## Intentional Local Changes (ported from `muslim_app`)

Keep these app-specific changes when merging an upstream release:

- `lib/quran.dart`
  - Includes the `QuranMenuController` part.
- `lib/src/quran/presentation/controllers/quran_menu_controller.dart`
  - Exposes a controller for opening the existing menu at the index, search,
    or bookmarks tab. Safely queues a request made before the toolbar attaches.
- `lib/src/pages/quran_library_screen.dart`
  - Accepts and forwards `menuController` to the top bar.
  - Exposes `isShowAudioSliderOnlyAfterAyahPlayback` so the host can keep the
    bottom player hidden during ordinary page taps.
- `lib/src/quran/presentation/widgets/tabs/quran_top_bar.dart`
  - Exposes `QuranLibraryIcon` and `QuranLibraryIconType` for reusing the
    package's menu, auto-scroll, and fonts SVG assets.
  - Supports a separately sized back icon, a compact bold label with an
    independent color, and a vertical content offset below it.
  - Menu-opening method accepts an initial tab.
  - Tajweed action respects `showTajweedButton`.
- `lib/src/quran/data/models/styles_models/index_tab_style.dart` and
  `lib/src/quran/presentation/widgets/tabs/index_tab_widget.dart`
  - Allow the host app to tint the surah-number SVG with its primary color
    while choosing a separate, contrast-safe numeral color.
- `lib/src/quran/presentation/widgets/tabs/bookmark_tab_widget.dart`
  - Expands bookmark groups that contain saved items when opened.
  - Keeps the row chevron pointing left in RTL layout.
- `lib/src/audio/controller/surah_state.dart`,
  `lib/src/audio/controller/extensions/ayah_ctrl_extension.dart`, and
  `lib/src/quran/presentation/controllers/quran/quran_getters.dart`
  - Track `isAyahAudioControlsRequested` so the bottom audio slider only
    appears when the user explicitly requests ayah playback, and clears it
    when playback fails or the user deselects the ayah.
- `lib/src/tasmee/controller/tasmee_ctrl.dart`
  - Migrates a saved online engine selection to the local engine (`sherpa_onnx`)
    and refreshes the control after checking model availability.
- `lib/src/tasmee/presentation/widgets/tasmee_settings_sheet.dart`
  - Presents a centered offline-download prompt with an animated download
    button and progress/readiness states (no engine selector).
  - A successful download opened from the microphone action can signal the
    flow to start recording automatically.
- `lib/src/tasmee/presentation/widgets/tasmee_control_widget.dart`
  - Provides compact captions for tasmee actions (supplied by `TasmeeStyle`)
    and opens model settings before recording when the local model is missing.
- `lib/src/quran/data/models/styles_models/ayah_menu_style.dart` and
  `lib/src/quran/presentation/widgets/ayah_menu_dialog.dart`
  - Support compact Arabic captions for audio, tafsir, copy, and the
    bookmark-color group via `AyahMenuStyle.copyWith`.
  - Captions use the icon size as a minimum width without clipping labels such
    as «صوت» and «تفسير».
  - Supports smaller `iconSize` and `actionLabelFontSize`.
  - Adds a divider between the copy action and the bookmark-color group.
  - Adds optional `showShareButton`, `shareButtonLabel`, `shareIconData`,
    `shareIconColor`, and `onSharePressed(AyahModel)` to render a share action
    right next to the copy button (keeps `share_plus` and host UI outside the
    package).

## Host App Usage Notes
- The host app hides the library's built-in menu and Tajweed buttons and renders
  its own labeled controls (`الفهرس`, `الخطوط`, `التسميع`, `التمرير`).
- The app-owned index action opens the library bottom sheet via
  `QuranMenuController` (no runtime widget-tree search).
- GetX (`Obx`, `Get.isRegistered`, `Get.find`) is used strictly inside the
  reader adapter
  (`lib/features/quran/presentation/widgets/reader/quran_library_reader.dart`).
  All app state lives in `QuranCubit`.
- Host Android `MainActivity` extends `AudioServiceActivity` (required by
  `audio_service` used by `AudioCtrl`).
- Android permissions merged from `packages/quran_library/android/src/main/AndroidManifest.xml`:
  `RECORD_AUDIO`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`.
  `android.permission.INTERNET` is declared in the host app's `AndroidManifest.xml`.

## Upgrade Procedure
1. Record the target upstream `quran_library` version before changing files.
2. Diff that upstream release against `packages/quran_library`. Merge upstream
   changes into the local copy — do **not** overwrite the folder wholesale.
3. Re-apply and verify every entry under **Intentional Local Changes** above,
   and update this file whenever a patch is added, removed, or changed.
4. Check package dependencies, Android plugin manifest, `LICENSE`, `NOTICE`,
   and bundled assets against upstream.
5. Update the package version in `packages/quran_library/pubspec.yaml` and run
   `flutter pub get` at the repository root.
6. Run `dart format .`, `flutter analyze`, and `flutter test test/features/quran`.
7. Confirm the root `pubspec.yaml` still uses `path: packages/quran_library`.

## Change Log
| Date | Upstream Base | Summary | Files Touched |
|---|---|---|---|
| 2026-12-25 | `quran_library` `5.0.1` | Initial vendored import from `D:\flutter_workspace\flutter_Projects\muslim_app` with all existing local patches | See list above |
| 2026-12-29 | `quran_library` `5.0.1` | Add optional share button & `onSharePressed(AyahModel)` callback next to copy in `AyahMenuDialog` | `ayah_menu_style.dart`, `ayah_menu_dialog.dart` |
