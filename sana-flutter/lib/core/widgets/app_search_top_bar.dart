import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_top_bar.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';

/// Top bar whose trailing search icon expands smoothly into a full-width
/// search field while the title fades out, and collapses back when closed.
class AppSearchTopBar extends StatefulWidget implements PreferredSizeWidget {
  const AppSearchTopBar({
    required this.title,
    required this.searchHintText,
    required this.searchLabel,
    required this.clearSearchLabel,
    required this.controller,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onStopSearch,
    required this.onStartSearch,
    this.onBackPressed,
    this.showBack = true,
    this.inputFormatters,
    this.maxLines = AppConstants.max1,
    super.key,
  });

  final String title;
  final String searchHintText;
  final String searchLabel;
  final String clearSearchLabel;
  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onStopSearch;
  final VoidCallback onStartSearch;
  final VoidCallback? onBackPressed;
  final bool showBack;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<AppSearchTopBar> createState() => _AppSearchTopBarState();
}

class _AppSearchTopBarState extends State<AppSearchTopBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _fieldOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms280,
      value: widget.isSearching ? AppConstants.one : AppConstants.zero,
    )..addStatusListener(_handleStatusChanged);

    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _titleOpacity = CurvedAnimation(
      parent: ReverseAnimation(_controller),
      curve: const Interval(0.35, AppConstants.one, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );
    _fieldOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, AppConstants.one, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.65, curve: Curves.easeIn),
    );
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) {
      // Unmount the TextField once the collapse animation finishes.
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(AppSearchTopBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSearching == widget.isSearching) return;
    if (context.shouldReduceMotion) {
      _controller.value = widget.isSearching
          ? AppConstants.one
          : AppConstants.zero;
      return;
    }
    if (widget.isSearching) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showField = widget.isSearching || !_controller.isDismissed;
    final reduceMotion = context.shouldReduceMotion;

    return AppTopBar(
      title: widget.title,
      showBack: widget.showBack,
      onBackPressed: widget.isSearching
          ? widget.onStopSearch
          : widget.onBackPressed,
      titleWidget: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          IgnorePointer(
            ignoring: widget.isSearching,
            child: FadeTransition(
              opacity: _titleOpacity,
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                maxLines: AppConstants.max1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font16W700Primary(context),
              ),
            ),
          ),
          if (showField)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ClipRect(
                child: SizeTransition(
                  axis: Axis.horizontal,
                  alignment: AlignmentDirectional.centerEnd,
                  sizeFactor: _expandAnimation,
                  child: FadeTransition(
                    opacity: _fieldOpacity,
                    child: AppTextField(
                      controller: widget.controller,
                      hintText: widget.searchHintText,
                      autofocus: widget.isSearching,
                      maxLines: widget.maxLines,
                      inputFormatters: widget.inputFormatters,
                      onChanged: widget.onSearchChanged,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      trailing: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : AppDurations.ms180,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: AppIconButton(
          key: ValueKey<bool>(widget.isSearching),
          icon: widget.isSearching ? AppIcons.close : AppIcons.search,
          semanticLabel: widget.isSearching
              ? widget.clearSearchLabel
              : widget.searchLabel,
          onPressed: widget.isSearching
              ? widget.onStopSearch
              : widget.onStartSearch,
        ),
      ),
    );
  }
}
