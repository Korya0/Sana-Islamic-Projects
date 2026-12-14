import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_spacing.dart';

extension AppBuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  double get screenBottom =>
      MediaQuery.viewPaddingOf(this).bottom + AppSpacing.screenBottomGap;

  double get screenPaddingX => AppSpacing.screenPaddingX;

  double get topPadding => MediaQuery.paddingOf(this).top;

  TextScaler get clampedTextScaler => MediaQuery.of(this).textScaler.clamp(
    minScaleFactor: AppConstants.textScaleMin,
    maxScaleFactor: AppConstants.textScaleMax,
  );

  Brightness get brightness => Theme.of(this).brightness;

  Widget withClampedTextScale(Widget child) => MediaQuery(
    data: MediaQuery.of(this).copyWith(textScaler: clampedTextScaler),
    child: child,
  );

  void unfocus() => FocusManager.instance.primaryFocus?.unfocus();

  Widget tapToUnfocus(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: unfocus,
    child: child,
  );
}
