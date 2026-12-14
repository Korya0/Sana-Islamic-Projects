import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';

class AppFadeSlide extends StatelessWidget {
  const AppFadeSlide({super.key, required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, AppConstants.slide06),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
