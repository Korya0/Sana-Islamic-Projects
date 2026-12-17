import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_durations.dart';

/// Delays [skeleton] until [loading] has lasted longer than [delay], so a
/// very fast load never flashes loading bones (spec Part 3: the custom azkar
/// list avoids a skeleton for very fast loads). Shows [child] whenever
/// [loading] is false, and nothing during the first [delay].
class AppDelayedSkeleton extends StatefulWidget {
  const AppDelayedSkeleton({
    required this.loading,
    required this.skeleton,
    required this.child,
    this.delay = AppDurations.ms300,
    super.key,
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;
  final Duration delay;

  @override
  State<AppDelayedSkeleton> createState() => _AppDelayedSkeletonState();
}

class _AppDelayedSkeletonState extends State<AppDelayedSkeleton> {
  Timer? _timer;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(AppDelayedSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading == widget.loading &&
        oldWidget.delay == widget.delay) {
      return;
    }
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _revealed = false;
    if (!widget.loading) return;
    _timer = Timer(widget.delay, () {
      if (mounted && widget.loading) setState(() => _revealed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.loading) return widget.child;
    return _revealed ? widget.skeleton : const SizedBox.shrink();
  }
}
