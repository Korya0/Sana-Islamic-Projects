import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_dial_painter.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_kaaba_icon.dart';

class QiblaCompassDial extends StatefulWidget {
  const QiblaCompassDial({
    required this.direction,
    required this.phoneHeading,
    required this.isFacing,
    super.key,
  });

  final double direction;
  final double? phoneHeading;
  final bool isFacing;

  @override
  State<QiblaCompassDial> createState() => _QiblaCompassDialState();
}

class _QiblaCompassDialState extends State<QiblaCompassDial> {
  double _animatedHeading = AppConstants.p0;
  double _previousAbsOffset = QiblaUiConstants.halfTurn;
  bool _isApproaching = true;

  @override
  void initState() {
    super.initState();
    _animatedHeading = widget.phoneHeading ?? AppConstants.p0;
    _previousAbsOffset = _computeAbsOffset(widget.direction, _animatedHeading);
  }

  @override
  void didUpdateWidget(QiblaCompassDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.phoneHeading ?? AppConstants.p0;
    final delta = AngleUtils.shortestTurn(target - _animatedHeading);
    _animatedHeading += delta;

    final absOffset = _computeAbsOffset(widget.direction, target);
    if (widget.isFacing) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset <
        _previousAbsOffset - QiblaUiConstants.directionDeadbandDegrees) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset >
        _previousAbsOffset + QiblaUiConstants.directionDeadbandDegrees) {
      _isApproaching = false;
      _previousAbsOffset = absOffset;
    }
  }

  double _computeAbsOffset(double qiblaDirection, double heading) =>
      AngleUtils.shortestTurn(qiblaDirection - heading).abs();

  @override
  Widget build(BuildContext context) {
    const diameter = QiblaUiConstants.dialDiameter;
    const radius = QiblaUiConstants.dialDiameter / 2;

    final targetHeading = _animatedHeading;
    final qiblaDirection = widget.direction;
    final isFacing = widget.isFacing;
    final targetApproach = (isFacing || _isApproaching)
        ? AppConstants.p1
        : AppConstants.p0;

    final activeColor = context.colors.iconBrand;
    final neutralColor = context.colors.iconNeutral;
    final backgroundColor = context.colors.scaffoldBackgroundColor;

    return Center(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: AppAnimatedValue(
          value: targetApproach,
          duration: AppDurations.ms150,
          builder: (context, approachFactor) => AppAnimatedValue(
            value: targetHeading,
            duration: AppDurations.ms150,
            builder: (context, animatedVal) {
              final normalizedHeading = AngleUtils.normalize(animatedVal);

              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Semantics(
                    label: context.l10n.qiblaCompassSemantics,
                    container: true,
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: const Size(diameter, diameter),
                          painter: CompassDialPainter(
                            heading: normalizedHeading,
                            qiblaDirection: qiblaDirection,
                            isFacing: isFacing,
                            approachFactor: approachFactor,
                            activeColor: activeColor,
                            neutralColor: neutralColor,
                            backgroundColor: backgroundColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top:
                        radius * (1 - QiblaUiConstants.ringRadiusRatio) -
                        QiblaUiConstants.kaabaBadgeRadius,
                    child: const CompassKaabaIcon(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
