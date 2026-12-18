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
import 'package:sana/core/widgets/animations/app_animated_value.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/constants/qibla_ui_constants.dart';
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

  /// Null while no compass heading is available; the card then shows a
  /// neutral icon instead of a misleading `0°`.
  final int? remainingDegrees;

  @override
  State<QiblaMessageCard> createState() => _QiblaMessageCardState();
}

class _QiblaMessageCardState extends State<QiblaMessageCard> {
  late String _displayedTitle;
  late String _displayedSubtitle;
  late QiblaGuidanceTone _displayedTone;
  int _leadingEpoch = 0;
  int _textEpoch = 0;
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

    if (oldWidget.tone != widget.tone) {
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
      if (_displayedTitle != widget.title) {
        _textEpoch++;
      }
      _displayedTitle = widget.title;
      _displayedSubtitle = widget.subtitle;
      _displayedTone = widget.tone;
      _lastTextChangeTime = timestamp;
    });
  }

  Color _resolveBarColor(BuildContext context, QiblaGuidanceTone tone) =>
      switch (tone) {
        QiblaGuidanceTone.success => context.colors.iconBrand,
        QiblaGuidanceTone.error => context.colors.errorText,
        QiblaGuidanceTone.normal => context.colors.iconDisabled,
      };

  @override
  void dispose() {
    _pendingTextTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barColor = _resolveBarColor(context, widget.tone);

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s24,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              child: Row(
                children: [
                  _LeadingSlot(
                    tone: widget.tone,
                    remainingDegrees: widget.remainingDegrees,
                    transitionEpoch: _leadingEpoch,
                  ),
                  const AppGap.horizontal(AppSpacing.s12),
                  Expanded(
                    child: _MessageText(
                      title: _displayedTitle,
                      subtitle: _displayedSubtitle,
                      tone: _displayedTone,
                      transitionEpoch: _textEpoch,
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: AppConstants.p0,
              bottom: AppConstants.p0,
              start: AppConstants.p0,
              width: QiblaUiConstants.messageCardBarWidth,
              child: _FillingBar(color: barColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _FillingBar extends StatefulWidget {
  const _FillingBar({required this.color});

  final Color color;

  @override
  State<_FillingBar> createState() => _FillingBarState();
}

class _FillingBarState extends State<_FillingBar> {
  late Color _from;
  int _transitionEpoch = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.color;
  }

  @override
  void didUpdateWidget(_FillingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color) {
      _from = oldWidget.color;
      _transitionEpoch++;
    }
  }

  @override
  Widget build(BuildContext context) => AppAnimatedValue(
    key: ValueKey(_transitionEpoch),
    value: AppConstants.p1,
    duration: AppDurations.ms400,
    builder: (context, progress) => CustomPaint(
      size: const Size(AppSpacing.s4, double.infinity),
      painter: _BarPainter(from: _from, to: widget.color, progress: progress),
    ),
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.from, required this.to, required this.progress});

  final Color from;
  final Color to;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = from);
    final filled = size.height * progress;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - filled, size.width, filled),
      Paint()..color = to,
    );
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.progress != progress;
}

class _LeadingSlot extends StatelessWidget {
  const _LeadingSlot({
    required this.tone,
    required this.remainingDegrees,
    required this.transitionEpoch,
  });

  final QiblaGuidanceTone tone;
  final int? remainingDegrees;
  final int transitionEpoch;

  @override
  Widget build(BuildContext context) {
    final childKey = ValueKey((tone, transitionEpoch));

    return SizedBox(
      width: AppSpacing.w72,
      height: AppSpacing.h52,
      child: Center(
        child: AppCrossFade(
          duration: AppDurations.ms180,
          child: switch (tone) {
            QiblaGuidanceTone.success => AppAnimatedValue(
              key: childKey,
              value: AppConstants.p1,
              duration: AppDurations.ms200,
              builder: (context, scale) => Transform.scale(
                scale:
                    AppConstants.iconScale85 +
                    (AppConstants.p1 - AppConstants.iconScale85) * scale,
                child: Icon(
                  AppIcons.checkCircle,
                  size: AppSpacing.icon40,
                  color: context.colors.iconBrand,
                ),
              ),
            ),
            QiblaGuidanceTone.error => Icon(
              AppIcons.error,
              key: childKey,
              size: AppSpacing.icon40,
              color: context.colors.errorText,
            ),
            QiblaGuidanceTone.normal =>
              remainingDegrees == null
                  ? Icon(
                      AppIcons.compass,
                      key: childKey,
                      size: AppSpacing.icon40,
                      color: context.colors.iconDisabled,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            maxLines: AppConstants.max3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
