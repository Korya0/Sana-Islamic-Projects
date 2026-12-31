import 'package:flutter/material.dart';
import 'package:quran_library/quran_library.dart';

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Theme-adapted styles for `QuranLibraryScreen` dialogs, menus, and bars.
DownloadFontsDialogStyle buildDownloadFontsDialogStyle(BuildContext context) {
  final colors = context.colors;
  final isDark = context.brightness == Brightness.dark;
  return DownloadFontsDialogStyle.defaults(isDark, context).copyWith(
    backgroundColor: colors.secondaryScaffoldBackgroundColor,
    dividerColor: colors.dividerColor,
    downloadButtonBackgroundColor: colors.actionPrimary,
    downloadingStyle: AppTextStyles.font14W500Primary(context),
    fontNameStyle: AppTextStyles.font16W700Primary(context),
    iconColor: colors.iconBrand,
    linearProgressBackgroundColor: colors.trackColor,
    linearProgressColor: colors.primary,
    notesColor: colors.textSecondary,
    notesStyle: AppTextStyles.font14W500Secondary(context),
    titleColor: colors.textPrimary,
    titleStyle: AppTextStyles.font16W700Primary(context),
    closeIconColor: colors.iconNeutral,
    backgroundGradient: LinearGradient(
      colors: [
        colors.secondaryScaffoldBackgroundColor,
        colors.secondaryScaffoldBackgroundColor,
      ],
    ),
  );
}

IndexTabStyle buildQuranIndexTabStyle(BuildContext context) {
  final isDark = context.brightness == Brightness.dark;
  final colors = context.colors;
  return IndexTabStyle.defaults(isDark: isDark, context: context).copyWith(
    surahNumberDecorationColor: colors.primary,
    surahNumberTextColor: colors.textOnPrimary,
  );
}

TopBottomQuranStyle buildQuranTopBottomStyle(BuildContext context) {
  final isDark = context.brightness == Brightness.dark;
  final colors = context.colors;
  return TopBottomQuranStyle.defaults(
    isDark: isDark,
    context: context,
  ).copyWith(
    surahNameColor: colors.textPrimary,
    juzTextColor: colors.textPrimary,
    hizbTextColor: colors.textPrimary,
    pageNumberColor: colors.textPrimary,
    sajdaNameColor: colors.textPrimary,
  );
}

AyahMenuStyle buildQuranAyahMenuStyle(
  BuildContext context, {
  void Function(AyahModel ayah)? onSharePressed,
}) {
  final isDark = context.brightness == Brightness.dark;
  final colors = context.colors;
  final l10n = context.l10n;
  return AyahMenuStyle.defaults(isDark: isDark, context: context).copyWith(
    showPlayAllButton: false,
    showShareButton: onSharePressed != null,
    shareButtonLabel: l10n.quranShare,
    onSharePressed: onSharePressed,
    iconSize: AppSpacing.icon20,
    playButtonLabel: l10n.quranAudio,
    tafsirButtonLabel: l10n.quranTafsir,
    copyButtonLabel: l10n.copy,
    bookmarksGroupLabel: l10n.quranBookmarks,
    actionLabelFontSize: AppSpacing.f10,
    actionLabelColor: colors.textPrimary,
  );
}

QuranTopBarStyle buildQuranTopBarStyle(
  BuildContext context, {
  required List<Widget> customTopBarWidgets,
}) {
  final isDark = context.brightness == Brightness.dark;
  final colors = context.colors;
  return QuranTopBarStyle.defaults(isDark: isDark, context: context).copyWith(
    showAudioButton: false,
    showBackButton: true,
    showMenuButton: false,
    showTasmeeButton: false,
    showAutoScrollButton: false,
    showFontsButton: false,
    showTajweedButton: false,
    backIconPath: AppAssets.quranBackArrow,
    backButtonLabel: context.l10n.back,
    backButtonIconSize: AppSpacing.icon16,
    backButtonLabelFontSize: AppSpacing.f11,
    backButtonLabelColor: colors.textPrimary,
    backButtonVerticalOffset: AppConstants.zero,
    iconColor: colors.iconPrimary,
    iconSize: AppSpacing.icon24,
    height: AppSpacing.h64,
    customTopBarWidgets: customTopBarWidgets,
  );
}
