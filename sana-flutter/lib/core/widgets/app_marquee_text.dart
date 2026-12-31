import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_marquee_scroller.dart';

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
