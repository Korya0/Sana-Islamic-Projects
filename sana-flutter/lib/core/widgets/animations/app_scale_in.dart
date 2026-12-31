import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';

class AppScaleIn extends StatelessWidget {
  const AppScaleIn({super.key, required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.scale(
        scale:
            AppConstants.iconScale85 +
            (AppConstants.one - AppConstants.iconScale85) * animation.value,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
      child: child,
    );
  }
}
