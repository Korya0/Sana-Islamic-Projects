import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show HapticFeedback, MissingPluginException;
import 'package:lottie/lottie.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

/// Floating guidance header displayed directly above the Qibla dial.
///
/// Keeps the existing double-haptic transition cues, 300 ms text throttle,
/// reduced-motion respect, and LTR numeric directionality while dropping the
/// legacy bordered card and side accent bar.
class QiblaGuidanceHeader extends StatefulWidget {
  const QiblaGuidanceHeader({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.remainingDegrees,
    this.guidanceKind,
    super.key,
  });

  final String title;
  final String subtitle;
  final QiblaGuidanceTone tone;

  /// Null while no compass heading is available; the header then shows a
  /// neutral compass icon instead of a misleading `0Â°`.
  final int? remainingDegrees;

  /// Optional explicit guidance kind for state-specific icons and turn arrows.
  final QiblaGuidanceKind? guidanceKind;

  @override
  State<QiblaGuidanceHeader> createState() => _QiblaGuidanceHeaderState();
}

class _QiblaGuidanceHeaderState extends State<QiblaGuidanceHeader> {
  late String _displayedTitle;
  late String _displayedSubtitle;
  late QiblaGuidanceTone _displayedTone;
  int _leadingEpoch = 0;
  int _textEpoch = 0;
  DateTime? _lastTextChangeTime;
  Timer? _pendingTextTimer;

  @override
  void initState() {
    super.initState();
    _displayedTitle = widget.title;
    _displayedSubtitle = widget.subtitle;
    _displayedTone = widget.tone;
  }

  @override
  void didUpdateWidget(QiblaGuidanceHeader oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tone != widget.tone &&
        (widget.tone == QiblaGuidanceTone.success ||
            widget.tone == QiblaGuidanceTone.error)) {
      unawaited(_playDoubleHaptic());
    }

    if (oldWidget.tone != widget.tone ||
        oldWidget.guidanceKind != widget.guidanceKind) {
      _leadingEpoch++;
    }

    if (widget.title != _displayedTitle ||
        widget.subtitle != _displayedSubtitle ||
        widget.tone != _displayedTone) {
      _scheduleTextUpdate();
    }
  }

  Future<void> _playDoubleHaptic() async {
    try {
      await HapticFeedback.vibrate();
      await Future<void>.delayed(AppDurations.ms200);
      if (!mounted) return;
      await HapticFeedback.vibrate();
    } on MissingPluginException {
      return;
    }
  }

  void _scheduleTextUpdate() {
    final now = DateTime.now();
    final lastTextChangeTime = _lastTextChangeTime;
    const throttle = AppDurations.ms300;
    final elapsed = lastTextChangeTime == null
        ? throttle
        : now.difference(lastTextChangeTime);

    if (elapsed >= throttle) {
      _pendingTextTimer?.cancel();
      _pendingTextTimer = null;
      _applyLatestText(now);
      return;
    }

    _pendingTextTimer?.cancel();
    _pendingTextTimer = Timer(throttle - elapsed, () {
      if (!mounted) return;
      _applyLatestText(DateTime.now());
    });
  }

  void _applyLatestText(DateTime timestamp) {
    setState(() {
      if (_displayedTitle != widget.title) {
        _textEpoch++;
      }
      _displayedTitle = widget.title;
      _displayedSubtitle = widget.subtitle;
      _displayedTone = widget.tone;
      _lastTextChangeTime = timestamp;
    });
  }

  @override
  void dispose() {
    _pendingTextTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.s16,
        end: AppSpacing.s16,
        top: AppSpacing.s8,
        bottom: AppSpacing.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LeadingSlot(
            tone: widget.tone,
            guidanceKind: widget.guidanceKind,
            remainingDegrees: widget.remainingDegrees,
            transitionEpoch: _leadingEpoch,
          ),
          const AppGap(AppSpacing.s8),
          _MessageText(
            title: _displayedTitle,
            subtitle: _displayedSubtitle,
            tone: _displayedTone,
            transitionEpoch: _textEpoch,
          ),
        ],
      ),
    ),
  );
}

class _LeadingSlot extends StatelessWidget {
  const _LeadingSlot({
    required this.tone,
    required this.guidanceKind,
    required this.remainingDegrees,
    required this.transitionEpoch,
  });

  final QiblaGuidanceTone tone;
  final QiblaGuidanceKind? guidanceKind;
  final int? remainingDegrees;
  final int transitionEpoch;

  @override
  Widget build(BuildContext context) {
    final childKey = ValueKey((tone, guidanceKind, transitionEpoch));
    final accentColor = tone.accent(context.colors);

    return SizedBox(
      height: AppSpacing.h52,
      child: Center(
        child: AppCrossFade(
          duration: AppDurations.ms180,
          child: switch (tone) {
            QiblaGuidanceTone.success => ColorFiltered(
              colorFilter: ColorFilter.mode(
                context.colors.primary,
                BlendMode.srcIn,
              ),
              child: Lottie.asset(
                AppAssets.qiblaCheckLottie,
                key: childKey,
                width: AppSpacing.w52,
                height: AppSpacing.h52,
                fit: BoxFit.contain,
                repeat: false,
                animate: !context.shouldReduceMotion,
              ),
            ),
            QiblaGuidanceTone.error => Icon(
              guidanceKind == QiblaGuidanceKind.notFlat
                  ? AppIcons.screenRotation
                  : AppIcons.error,
              key: childKey,
              size: AppSpacing.icon32,
              color: accentColor,
            ),
            QiblaGuidanceTone.normal =>
              remainingDegrees == null
                  ? Icon(
                      AppIcons.compass,
                      key: childKey,
                      size: AppSpacing.icon32,
                      color: accentColor,
                    )
                  : Directionality(
                      key: childKey,
                      textDirection: TextDirection.ltr,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.l10n.qiblaDegreesLabel(remainingDegrees!),
                          style: AppTextStyles.font48W800Primary(context),
                        ),
                      ),
                    ),
          },
        ),
      ),
    );
  }
}

class _MessageText extends StatelessWidget {
  const _MessageText({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.transitionEpoch,
  });

  final String title;
  final String subtitle;
  final QiblaGuidanceTone tone;
  final int transitionEpoch;

  @override
  Widget build(BuildContext context) {
    final titleStyle = switch (tone) {
      QiblaGuidanceTone.success => AppTextStyles.font16W700Brand(context),
      QiblaGuidanceTone.error => AppTextStyles.font16W700Error(context),
      QiblaGuidanceTone.normal => AppTextStyles.font16W700Primary(context),
    };

    return AppCrossFade(
      duration: AppDurations.ms180,
      child: Column(
        key: ValueKey((title, transitionEpoch)),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: titleStyle,
            maxLines: AppConstants.max2,
            overflow: TextOverflow.ellipsis,
          ),
          const AppGap(AppSpacing.s4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.font14W500Secondary(context),
            maxLines: AppConstants.max2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
