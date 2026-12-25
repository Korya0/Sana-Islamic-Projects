import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/reader/microphone_permission_sheet.dart';
import 'package:sana/features/quran/presentation/widgets/reader/quran_reader_styles.dart';
import 'package:sana/features/quran/presentation/widgets/reader/quran_top_bar_action.dart';

/// Adapter hosting [QuranLibraryScreen] with Sana's custom top bar, fonts
/// dialog, auto-scroll, tasmee microphone flow, and clean disposal.
///
/// NOTE: Direct `get` package usage (`Obx`, `Get.isRegistered`, `Get.find`) is
/// intentionally confined to this adapter file.
class QuranLibraryReader extends StatefulWidget {
  const QuranLibraryReader({super.key, this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  State<QuranLibraryReader> createState() => _QuranLibraryReaderState();
}

class _QuranLibraryReaderState extends State<QuranLibraryReader> {
  final QuranMenuController _menuController = QuranMenuController();
  bool _isTogglingTasmee = false;

  @override
  void initState() {
    super.initState();
    AudioCtrl.instance.state.isAyahAudioControlsRequested.value = false;
    if (widget.initialShortcut != null) {
      // Ensure the library top bar mounts on the first frame so
      // QuranMenuController attaches and opens the shortcut immediately
      // without waiting for the user to tap the screen.
      QuranCtrl.instance.isShowControl.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openShortcut());
    }
  }

  @override
  void dispose() {
    // The library controllers are global; stop the work they own so their
    // ticker, microphone session and audio do not outlive the reader route.
    if (AutoScrollCtrl.instance.state.isActive.value) {
      AutoScrollCtrl.instance.stopAutoScroll();
    }
    if (TasmeeCtrl.instance.state.isTasmeeMode.value) {
      TasmeeCtrl.instance.exitTasmeeMode();
    }
    _stopAudio();
    _menuController.dispose();
    super.dispose();
  }

  void _stopAudio() {
    if (!Get.isRegistered<AudioCtrl>()) return;
    final audioCtrl = Get.find<AudioCtrl>();
    final audioState = audioCtrl.state;
    if (!audioState.isPlaying.value &&
        !audioState.isAyahAudioControlsRequested.value &&
        !audioState.isPlayingSurahsMode) {
      return;
    }
    audioState.isPlayingSurahsMode = false;
    unawaited(audioState.stopAllAudio());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.brightness == Brightness.dark;

    return QuranLibraryScreen(
      parentContext: context,
      menuController: _menuController,
      isDark: isDark,
      appLanguageCode: AppConstants.arLocaleCode,
      indexTabStyle: buildQuranIndexTabStyle(context, isDark),
      isShowTabBar: false,
      isShowDisplayModeBar: false,
      isShowAudioSlider: true,
      isShowAudioSliderOnlyAfterAyahPlayback: true,
      downloadFontsDialogStyle: buildDownloadFontsDialogStyle(context),
      bannerStyle: BannerStyle.downloadFonts(isDark: isDark, context: context)
          .copyWith(
            bannerSvgWidth: AppSpacing.w150,
            bannerSvgHeight: AppSpacing.h40,
          ),
      topBottomQuranStyle: buildQuranTopBottomStyle(context, isDark),
      topBarStyle: buildQuranTopBarStyle(
        context,
        isDark: isDark,
        customTopBarWidgets: _buildTopBarWidgets(context),
      ),
      ayahMenuStyle: buildQuranAyahMenuStyle(context, isDark),
    );
  }

  List<Widget> _buildTopBarWidgets(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return [
      const AppActionToolbarDivider(direction: Axis.horizontal),
      QuranTopBarAction(
        iconWidget: QuranLibraryIcon(
          type: QuranLibraryIconType.menu,
          size: AppSpacing.icon16,
          color: colors.iconPrimary,
        ),
        label: l10n.quranIndex,
        width: AppSpacing.w52,
        labelFontSize: AppSpacing.f11,
        onPressed: _menuController.openMenu,
      ),
      const AppActionToolbarDivider(direction: Axis.horizontal),
      QuranTopBarAction(
        iconWidget: QuranLibraryIcon(
          type: QuranLibraryIconType.fonts,
          size: AppSpacing.icon16,
          color: colors.iconPrimary,
        ),
        label: l10n.quranFonts,
        width: AppSpacing.w52,
        labelFontSize: AppSpacing.f11,
        onPressed: () => _showFontsDialog(context),
      ),
      const Spacer(),
      Obx(() {
        final isActive = TasmeeCtrl.instance.state.isTasmeeMode.value;
        return QuranTopBarAction(
          icon: AppIcons.microphone,
          label: isActive ? l10n.quranTasmeeEnabled : l10n.quranTasmeeDisabled,
          width: AppSpacing.w88,
          iconSize: AppSpacing.icon16,
          labelFontSize: AppSpacing.f11,
          iconColor: isActive ? colors.iconPrimary : colors.iconDisabled,
          labelColor: isActive ? null : colors.textDisabled,
          onPressed: () => unawaited(_toggleTasmee()),
        );
      }),
      const AppActionToolbarDivider(direction: Axis.horizontal),
      Obx(() {
        final isActive = AutoScrollCtrl.instance.state.isActive.value;
        return QuranTopBarAction(
          iconWidget: QuranLibraryIcon(
            type: QuranLibraryIconType.autoScroll,
            size: AppSpacing.icon16,
            color: isActive ? colors.iconPrimary : colors.iconDisabled,
          ),
          label: isActive
              ? l10n.quranAutoScrollEnabled
              : l10n.quranAutoScrollDisabled,
          width: AppSpacing.w88,
          labelFontSize: AppSpacing.f11,
          labelColor: isActive ? null : colors.textDisabled,
          onPressed: _toggleAutoScroll,
        );
      }),
    ];
  }

  Future<void> _toggleTasmee() async {
    if (_isTogglingTasmee) return;
    final tasmeeController = TasmeeCtrl.instance;
    if (tasmeeController.state.isTasmeeMode.value) {
      tasmeeController.toggleTasmeeMode();
      return;
    }

    _isTogglingTasmee = true;
    try {
      final result = await getIt<MicrophonePermissionService>()
          .checkPermission();
      if (!mounted) return;

      switch (result) {
        case Success(value: MicrophonePermissionStatus.granted):
          tasmeeController.toggleTasmeeMode();
        case Success(value: final status):
          await AppBottomSheet.show<void>(
            context,
            title: context.l10n.quranTasmee,
            closeTooltip: context.l10n.close,
            body: MicrophonePermissionSheet(
              initialStatus: status,
              onGranted: _activateTasmee,
            ),
          );
        case FailureResult(:final failure):
          AppToast.showError(context, failure);
      }
    } finally {
      _isTogglingTasmee = false;
    }
  }

  void _activateTasmee() {
    if (!mounted) return;
    TasmeeCtrl.instance.toggleTasmeeMode();
  }

  void _toggleAutoScroll() {
    final controller = AutoScrollCtrl.instance;
    if (controller.state.isActive.value) {
      controller.stopAutoScroll();
    } else {
      controller.startAutoScroll(
        QuranCtrl.instance.state.currentPageNumber.value,
      );
    }
  }

  void _showFontsDialog(BuildContext context) {
    unawaited(
      AppDialog.show(
        context,
        title: context.l10n.quranFonts,
        closeTooltip: context.l10n.close,
        content: FontsDownloadWidget(
          downloadFontsDialogStyle: buildDownloadFontsDialogStyle(context),
          languageCode: AppConstants.arLocaleCode,
          isDark: context.brightness == Brightness.dark,
          isFontsLocal: false,
          ctrl: QuranCtrl.instance,
        ),
      ),
    );
  }

  void _openShortcut() {
    if (!mounted) return;
    final shortcut = widget.initialShortcut;
    if (shortcut == null) return;
    final tabIndex = shortcut.tabIndexFor(AppConstants.quranMenuTabCount);
    if (tabIndex == null) return;
    _menuController.openMenu(initialTabIndex: tabIndex);
  }
}
