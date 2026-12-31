import 'package:flutter/material.dart';

enum BottomNavTabLabel { home, adhkar, settings }

class BottomNavTabConfig {
  const BottomNavTabConfig({required this.label, required this.iconBuilder});

  final BottomNavTabLabel label;
  final Widget Function(Color color) iconBuilder;
}
