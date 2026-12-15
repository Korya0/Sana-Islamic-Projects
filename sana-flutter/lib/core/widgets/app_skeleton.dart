import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/animations/app_shimmer.dart';

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(child: child);
  }
}

class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.isCircle = false,
  });

  final double? width;
  final double height;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (isCircle ? height : null),
      height: height,
      decoration: BoxDecoration(
        color: context.colors.textDisabled,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle
            ? null
            : BorderRadius.circular(height * AppConstants.boxRadius50),
      ),
    );
  }
}
