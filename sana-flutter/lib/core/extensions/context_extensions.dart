import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_spacing.dart';

extension AppBuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  double get screenBottom =>
      MediaQuery.viewPaddingOf(this).bottom + AppSpacing.s16;

  double get screenPaddingX => AppSpacing.s16;

  double get topPadding => MediaQuery.paddingOf(this).top;

  double get screenHeight => MediaQuery.sizeOf(this).height;

  TextScaler get clampedTextScaler => MediaQuery.of(this).textScaler.clamp(
    minScaleFactor: AppConstants.scale80,
    maxScaleFactor: AppConstants.scale200,
  );

  Brightness get brightness => Theme.of(this).brightness;

  Widget withClampedTextScale(Widget child) => MediaQuery(
    data: MediaQuery.of(this).copyWith(textScaler: clampedTextScaler),
    child: child,
  );

  bool get shouldReduceMotion => MediaQuery.of(this).disableAnimations;

  double get keyboardHeight => MediaQuery.viewInsetsOf(this).bottom;

  double get maxSheetHeight =>
      MediaQuery.sizeOf(this).height * AppConstants.sheet90;

  TextDirection get directionality => Directionality.of(this);

  void unfocus() => FocusManager.instance.primaryFocus?.unfocus();

  Widget tapToUnfocus(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: unfocus,
    child: child,
  );
}
