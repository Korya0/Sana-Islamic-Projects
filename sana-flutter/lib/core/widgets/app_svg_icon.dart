import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders a bundled SVG asset as an icon-sized glyph with optional tinting.
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon(
    this.assetPath, {
    required this.size,
    this.color,
    this.flipX = false,
    super.key,
  });

  final String assetPath;
  final double size;
  final Color? color;
  final bool flipX;

  @override
  Widget build(BuildContext context) {
    final tint = color;
    final svg = SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
    );
    return flipX ? Transform.flip(flipX: true, child: svg) : svg;
  }
}
