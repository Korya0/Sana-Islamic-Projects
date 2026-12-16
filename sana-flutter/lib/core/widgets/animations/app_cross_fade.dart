import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';

/// Fades between children whenever [child] changes (keyed children),
/// skipped under reduce motion. With [expand], outgoing and incoming
/// children share the available space instead of the switcher sizing to
/// the biggest one.
class AppCrossFade extends StatelessWidget {
  const AppCrossFade({
    required this.child,
    this.duration = AppDurations.ms180,
    this.expand = false,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.shouldReduceMotion ? Duration.zero : duration,
      layoutBuilder: expand
          ? (current, previous) =>
                Stack(fit: StackFit.expand, children: [...previous, ?current])
          : AnimatedSwitcher.defaultLayoutBuilder,
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: child,
    );
  }
}
