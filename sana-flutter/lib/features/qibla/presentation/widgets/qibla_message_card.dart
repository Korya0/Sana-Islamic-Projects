import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show HapticFeedback, MissingPluginException;
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class QiblaMessageCard extends StatefulWidget {
  const QiblaMessageCard({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.remainingDegrees,
    super.key,
  });

  final String title;
  final String subtitle;
  final QiblaGuidanceTone tone;

  /// Null while no compass heading is available; avoids a misleading `0°`.
  final int? remainingDegrees;

  @override
  State<QiblaMessageCard> createState() => _QiblaMessageCardState();
}

class _QiblaMessageCardState extends State<QiblaMessageCard> {
  late String _displayedTitle;
  late String _displayedSubtitle;
  late QiblaGuidanceTone _displayedTone;
  DateTime _lastTextChangeTime = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _pendingTextTimer;

  @override
  void initState() {
    super.initState();
    _displayedTitle = widget.title;
    _displayedSubtitle = widget.subtitle;
    _displayedTone = widget.tone;
  }

  @override
  void didUpdateWidget(QiblaMessageCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tone != widget.tone &&
        (widget.tone == QiblaGuidanceTone.success ||
            widget.tone == QiblaGuidanceTone.error)) {
      unawaited(_playDoubleHaptic());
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
      await HapticFeedback.vibrate();
    } on MissingPluginException {
      return;
    }
  }

  void _scheduleTextUpdate() {
    final now = DateTime.now();
    final elapsed = now.difference(_lastTextChangeTime);
    const throttle = AppDurations.ms300;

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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (
      IconData icon,
      Color accentColor,
      TextStyle titleStyle,
    ) = switch (_displayedTone) {
      QiblaGuidanceTone.success => (
        AppIcons.checkCircle,
        colors.successColor,
        AppTextStyles.font16W700Brand(context),
      ),
      QiblaGuidanceTone.error => (
        AppIcons.error,
        colors.errorText,
        AppTextStyles.font16W700Error(context),
      ),
      QiblaGuidanceTone.normal => (
        AppIcons.compass,
        colors.iconBrand,
        AppTextStyles.font16W700Primary(context),
      ),
    };

    final showDegrees =
        widget.remainingDegrees != null &&
        _displayedTone == QiblaGuidanceTone.normal;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Row(
        children: [
          Icon(icon, size: AppSpacing.icon32, color: accentColor),
          const AppGap.horizontal(AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _displayedTitle,
                  style: titleStyle,
                  maxLines: AppConstants.max2,
                  overflow: TextOverflow.ellipsis,
                ),
                const AppGap(AppSpacing.s4),
                Text(
                  _displayedSubtitle,
                  style: AppTextStyles.font12W500Secondary(context),
                  maxLines: AppConstants.max3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (showDegrees) ...[
            const AppGap.horizontal(AppSpacing.s12),
            Text(
              context.l10n.qiblaDegreesLabel(widget.remainingDegrees!),
              style: AppTextStyles.font16W700Brand(context),
            ),
          ],
        ],
      ),
    );
  }
}
