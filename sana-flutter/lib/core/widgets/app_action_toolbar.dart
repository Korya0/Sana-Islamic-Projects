import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_card.dart';

/// Bordered action strip used by quick-action toolbars (e.g. Quran reading
/// section and reader overlay). Uses [AppCard] as its surface.
class AppActionToolbar extends StatelessWidget {
  const AppActionToolbar({
    required this.items,
    super.key,
    this.direction = Axis.horizontal,
    this.shouldSpreadHorizontally = false,
  }) : assert(items.length > 0),
       assert(!shouldSpreadHorizontally || direction == Axis.horizontal);

  final List<Widget> items;
  final Axis direction;
  final bool shouldSpreadHorizontally;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shouldSpread =
            shouldSpreadHorizontally && constraints.hasBoundedWidth;
        final content = _ToolbarItems(
          items: items,
          direction: direction,
          shouldSpread: shouldSpread,
        );

        final toolbar = AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s6,
            vertical: AppSpacing.s2,
          ),
          child: content,
        );

        if (shouldSpread) {
          return SizedBox(width: constraints.maxWidth, child: toolbar);
        }
        return toolbar;
      },
    );
  }
}

/// Hairline divider placed between items inside [AppActionToolbar].
class AppActionToolbarDivider extends StatelessWidget {
  const AppActionToolbarDivider({required this.direction, super.key});

  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final isHorizontal = direction == Axis.horizontal;
    return Container(
      width: isHorizontal ? AppSpacing.bw1 : double.infinity,
      height: isHorizontal ? AppSpacing.h30 : AppSpacing.bw1,
      margin: isHorizontal
          ? const EdgeInsets.symmetric(horizontal: AppSpacing.s4)
          : const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      color: context.colors.dividerColor,
    );
  }
}

class _ToolbarItems extends StatelessWidget {
  const _ToolbarItems({
    required this.items,
    required this.direction,
    required this.shouldSpread,
  });

  final List<Widget> items;
  final Axis direction;
  final bool shouldSpread;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        children.add(AppActionToolbarDivider(direction: direction));
      }
      children.add(items[index]);
    }

    return Flex(
      direction: direction,
      mainAxisSize: shouldSpread ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: shouldSpread
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      crossAxisAlignment: direction == Axis.vertical
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: children,
    );
  }
}
