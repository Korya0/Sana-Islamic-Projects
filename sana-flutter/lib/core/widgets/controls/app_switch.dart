import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

class AppSwitch extends StatefulWidget {
  const AppSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.switchKey,
    this.mergeSemantics = false,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Key? switchKey;
  final bool mergeSemantics;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

class _AppSwitchState extends State<AppSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleX;
  late final Animation<double> _scaleY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms200,
    );
    _scaleX = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 55,
      ),
    ]).animate(_controller);
    _scaleY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.94)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.94, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 55,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant AppSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _playSquash();
    }
  }

  void _playSquash() {
    if (!mounted || context.shouldReduceMotion) return;
    _controller
      ..stop()
      ..forward(from: 0);
  }

  void _handleChanged(bool value) {
    HapticFeedback.selectionClick();
    widget.onChanged?.call(value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final switchControl = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scaleX: _scaleX.value,
          scaleY: _scaleY.value,
          child: child,
        );
      },
      child: Switch.adaptive(
        key: widget.switchKey,
        value: widget.value,
        onChanged: widget.onChanged == null ? null : _handleChanged,
      ),
    );

    final text = widget.label;
    if (text == null || text.isEmpty) return switchControl;

    final row = Row(
      children: [
        Expanded(
          child: Text(text, style: AppTextStyles.font14W700Primary(context)),
        ),
        switchControl,
      ],
    );
    return widget.mergeSemantics ? MergeSemantics(child: row) : row;
  }
}
