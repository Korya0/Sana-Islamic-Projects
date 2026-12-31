import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';

abstract final class QiblaUiConstants {
  QiblaUiConstants._();

  static const double dialDiameter = 260;
  static const int compassTicks = 72;
  static const double tickAngleStepDegrees = 5.0;
  static const double ringRadiusRatio = 0.84;
  static const double innerRingRadiusRatio = 0.72;
  static const double cardinalRadiusRatio = 0.57;
  static const double chevronArcRadiusRatio = 0.96;
  static const double needleTipRatio = AppConstants.half50;
  static const double needleTailRatio = 0.16;
  static const double needleHalfWidth = 6.5;
  static const int majorTickInterval = 18;
  static const int kaabaClearanceSteps = 2;
  static const double chevronStepDegrees = 10.0;
  static const double maxChevronArcDegrees = 68.0;
  static const double minChevronArcDegrees = 12.0;
  static const double chevronHalfSize = 4.5;
  static const double dimmedDialOpacity = 0.36;
  static const double waitingDialOpacity = 0.44;
  static const double haloOuterOpacity = 0.24;
  static const double haloInnerOpacity = 0.42;
  static const double directionDeadbandDegrees = 0.8;
  static const double kaabaBadgeSize = AppSpacing.s32;
  static const double kaabaBadgeRadius = kaabaBadgeSize * 0.5;
  static const double calibrationIconWidth = 92;
  static const double calibrationIconHeight = 46;

  static const double nonFacingRingOpacity = 0.72;
  static const double facingInnerRingOpacity = 0.30;
  static const double innerRingOpacity = 0.18;
  static const double haloMidOpacity = 0.08;
  static const double haloRadiusRatio = 1.18;
  static const List<double> haloGradientStops = [
    AppConstants.zero,
    0.58,
    AppConstants.one,
  ];
  static const double pausedTickOpacityRatio = 0.72;
  static const double facingTickHighlightOpacity = AppConstants.one;
  static const double facingTickIdleOpacity = 0.25;
  static const int facingTickHighlightSteps = 6;
  static const double turnHighlightWindowDegrees = 18;
  static const double turnTickPeakOpacity = 0.9;
  static const double turnTickBaseOpacity = AppConstants.opacity40;
  static const double turnTickApproachWeight = 0.6;
  static const double normalCardinalOpacity = 0.85;
  static const List<(String, double)> cardinalDirections = [
    ('N', 0),
    ('E', 90),
    ('S', 180),
    ('W', 270),
  ];
  static const double cardinalFontSize = AppSpacing.f12;
  static const double cardinalLetterSpacing = 0.4;
  static const double tickOuterInset = 3.5;
  static const double chevronEndGapDegrees = 9;
  static const double chevronMinimumEndDegrees = 6;
  static const int chevronMinimumCount = 2;
  static const int chevronMaximumCount = 6;
  static const double chevronStrokeWidth = 1.8;
  static const double chevronStartDegrees = 8;
  static const double chevronStartOpacity = 0.22;
  static const double chevronTravelOpacity = 0.78;
  static const double chevronApproachBaseOpacity = 0.55;
  static const double chevronApproachWeight = 0.45;
  static const double chevronWingOffsetRatio = 0.55;
  static const double chevronTipOffsetRatio = 0.65;
  static const double needleCenterNotch = AppSpacing.s2;
  static const double needleTailHalfWidthRatio = 0.72;
  static const double facingNeedleTailOpacity = 0.45;
  static const double needleTailOpacity = 0.28;
  static const double centerHubRadius = 6.5;
  static const double centerHubCoreRadius = 2.4;
  static const double calibrationCurveWidthRatio = 0.35;
  static const double calibrationOpacity = 0.45;
  static const double calibrationStrokeWidth = 2.6;
  static const double badgeShadowBlurRadius = 18;
  static const double badgeShadowSpreadRadius = 3;
}
