import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppMarqueeScroller extends StatefulWidget {
  const AppMarqueeScroller({
    super.key,
    required this.text,
    required this.style,
    required this.contentWidth,
    required this.viewportWidth,
  });

  final String text;
  final TextStyle style;
  final double contentWidth;
  final double viewportWidth;

  @override
  State<AppMarqueeScroller> createState() => _AppMarqueeScrollerWidgetState();
}

class _AppMarqueeScrollerWidgetState extends State<AppMarqueeScroller>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final _controller = AnimationController(vsync: this)
    ..addListener(_onTick);
  double _pauseFraction = 0;
  bool _reducedMotion = false;

  double get _gap => widget.viewportWidth * AppConstants.tenth;

  double get _cycle => widget.contentWidth + _gap;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant AppMarqueeScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentWidth != widget.contentWidth ||
        oldWidget.viewportWidth != widget.viewportWidth) {
      _start();
      if (!_reducedMotion) _controller.repeat();
    }
  }

  void _syncMotion() {
    _reducedMotion = context.shouldReduceMotion;
    if (_reducedMotion) {
      _controller.stop();
      if (_scroll.hasClients) _scroll.jumpTo(AppConstants.zero);
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _start() {
    final pauseMs = AppDurations.s2.inMilliseconds;
    final travelMs = (_cycle / AppConstants.speed28 * 1000).round();
    final safeTravelMs = travelMs < 1 ? 1 : travelMs;
    _pauseFraction = pauseMs / (pauseMs + safeTravelMs);
    _controller
      ..value = AppConstants.zero
      ..duration = Duration(milliseconds: pauseMs + safeTravelMs);
  }

  void _onTick() {
    if (_reducedMotion) return;
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    final t = ((_controller.value - _pauseFraction) / (1 - _pauseFraction))
        .clamp(AppConstants.zero, AppConstants.one);
    _scroll.jumpTo(t * _cycle);
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MarqueeLabel(text: widget.text, style: widget.style),
          AppGap.horizontal(_gap),
          ExcludeSemantics(
            child: _MarqueeLabel(text: widget.text, style: widget.style),
          ),
        ],
      ),
    ),
  );
}

class _MarqueeLabel extends StatelessWidget {
  const _MarqueeLabel({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: AppConstants.max1,
    softWrap: false,
    overflow: TextOverflow.visible,
    style: style,
  );
}
