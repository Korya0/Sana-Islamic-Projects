import 'package:flutter/material.dart';

/// One action shown in the shared adhkar counter menu.
class AdhkarCounterAction {
  const AdhkarCounterAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    this.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isDanger;
  final Key? key;
}
