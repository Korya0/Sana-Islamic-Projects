import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppMarqueeText extends StatefulWidget {
  const AppMarqueeText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  State<AppMarqueeText> createState() => _AppMarqueeTextState();
}

class _AppMarqueeTextState extends State<AppMarqueeText> {
  double? _textWidth;
  String? _cachedText;
  TextStyle? _cachedStyle;
  TextDirection? _cachedDirection;
  TextScaler? _cachedScaler;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measureIfStale();
  }

  @override
  void didUpdateWidget(covariant AppMarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _measureIfStale();
    }
  }

  bool _isStale(BuildContext context) {
    if (_textWidth == null) return true;
    final mergedStyle = DefaultTextStyle.of(context).style.merge(widget.style);
    return _cachedText != widget.text ||
        _cachedStyle != mergedStyle ||
        _cachedDirection != context.directionality ||
        _cachedScaler != context.clampedTextScaler;
  }

  void _measureIfStale() {
    if (!_isStale(context)) return;
    _measure(context);
  }

  void _measure(BuildContext context) {
    final mergedStyle = DefaultTextStyle.of(context).style.merge(widget.style);
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: mergedStyle),
      textDirection: context.directionality,
      textScaler: context.clampedTextScaler,
      maxLines: AppConstants.max1,
    )..layout();
    final width = painter.width;
    painter.dispose();

    _cachedText = widget.text;
    _cachedStyle = mergedStyle;
    _cachedDirection = context.directionality;
    _cachedScaler = context.clampedTextScaler;
    _textWidth = width;
  }

  @override
  Widget build(BuildContext context) {
    if (context.shouldReduceMotion) {
      return Text(
        widget.text,
        textAlign: widget.textAlign,
        maxLines: AppConstants.max1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    if (_textWidth == null) _measure(context);
    final textWidth = _textWidth ?? AppConstants.zero;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrolls =
            constraints.hasBoundedWidth &&
            constraints.maxWidth > 0 &&
            textWidth > constraints.maxWidth;

        if (!scrolls) {
          return Text(
            widget.text,
            textAlign: widget.textAlign,
            maxLines: AppConstants.max1,
            overflow: TextOverflow.ellipsis,
            style: widget.style,
          );
        }

        return AppMarqueeScroller(
          text: widget.text,
          style: widget.style,
          contentWidth: textWidth,
          viewportWidth: constraints.maxWidth,
        );
      },
    );
  }
}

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
