import 'package:flutter/material.dart';

// Only tap target in features.
class AppPressable extends StatelessWidget {
  const AppPressable({super.key, required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: onPressed, child: child);
  }
}
