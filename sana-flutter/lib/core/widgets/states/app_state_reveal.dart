import 'package:flutter/material.dart';

import 'package:sana/core/widgets/animations/app_fade_slide.dart';

class AppStateReveal extends StatelessWidget {
  const AppStateReveal({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(animation: animation, child: child);
  }
}
