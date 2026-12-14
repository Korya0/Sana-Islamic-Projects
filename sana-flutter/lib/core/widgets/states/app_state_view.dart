import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_button.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';
import 'package:sana/core/widgets/states/app_state_steps.dart';

enum AppStateVariant { screen, sheet, dialog, inline }

class AppStateView extends StatefulWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.steps = const [],
    this.buttonLabel,
    this.onPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
    this.variant = AppStateVariant.screen,
    this.fillHeight,
    this.iconColor,
  }) : assert((buttonLabel == null) == (onPressed == null));

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final AppStateVariant variant;
  final double? fillHeight;
  final Color? iconColor;

  @override
  State<AppStateView> createState() => _AppStateViewState();
}

class _AppStateViewState extends State<AppStateView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<Animation<double>> _stepAnimations = [];
  late final Animation<double> _headerAnimation;
  late final Animation<double> _iconAnimation;
  late final Animation<double> _buttonAnimation;
  late final Animation<double> _inlineAnimation;
  bool _started = false;

  bool get _isScreen => widget.variant == AppStateVariant.screen;
  bool get _isInline => widget.variant == AppStateVariant.inline;

  Animation<double> _window(int startMs, int endMs, Curve curve, int totalMs) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(startMs / totalMs, endMs / totalMs, curve: curve),
    );
  }

  @override
  void initState() {
    super.initState();
    final count = widget.steps.length;
    final headerMs = AppDurations.ms300.inMilliseconds;
    final stepStartMs = AppDurations.ms100.inMilliseconds;
    final stepStaggerMs = AppDurations.ms50.inMilliseconds;
    final stepDurationMs = AppDurations.ms200.inMilliseconds;
    final buttonDurationMs = AppDurations.ms200.inMilliseconds;
    final inlineDurationMs = AppDurations.ms200.inMilliseconds;
    final stepsEnd = count == 0
        ? headerMs
        : stepStartMs + (count - 1) * stepStaggerMs + stepDurationMs;
    final totalMs = _isInline
        ? inlineDurationMs
        : widget.buttonLabel == null
        ? stepsEnd
        : stepsEnd + buttonDurationMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    final animated = _isScreen;
    final complete = kAlwaysCompleteAnimation;
    _headerAnimation = animated
        ? _window(0, headerMs, Curves.easeOut, totalMs)
        : complete;
    _iconAnimation = animated
        ? _window(0, headerMs, Curves.easeOutBack, totalMs)
        : complete;
    _stepAnimations.addAll([
      for (var i = 0; i < count; i++)
        animated
            ? _window(
                stepStartMs + i * stepStaggerMs,
                stepStartMs + i * stepStaggerMs + stepDurationMs,
                Curves.easeOut,
                totalMs,
              )
            : complete,
    ]);
    _buttonAnimation = animated
        ? _window(
            stepsEnd,
            stepsEnd + buttonDurationMs,
            Curves.easeOut,
            totalMs,
          )
        : complete;
    _inlineAnimation = _isInline
        ? _window(0, inlineDurationMs, Curves.easeOut, totalMs)
        : complete;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion || !(_isScreen || _isInline)) {
      _controller.value = AppConstants.p1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (widget.variant) {
      AppStateVariant.screen => _StateScreenBody(
        icon: widget.icon,
        iconColor: widget.iconColor,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        fillHeight: widget.fillHeight,
        headerAnimation: _headerAnimation,
        iconAnimation: _iconAnimation,
        stepAnimations: _stepAnimations,
        buttonAnimation: _buttonAnimation,
      ),
      AppStateVariant.sheet => _StateCompact(
        icon: widget.icon,
        iconColor: widget.iconColor,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s24,
          AppSpacing.s8,
          AppSpacing.s24,
          AppSpacing.s24,
        ),
        iconBeside: false,
        buttonGap: AppSpacing.s24,
        expandButton: true,
      ),
      AppStateVariant.dialog => _StateCompact(
        icon: widget.icon,
        iconColor: widget.iconColor,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: const EdgeInsets.all(AppSpacing.s20),
        iconBeside: true,
        buttonGap: AppSpacing.s20,
        expandButton: true,
      ),
      AppStateVariant.inline => _StateCompact(
        icon: widget.icon,
        iconColor: widget.iconColor,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: const EdgeInsets.all(AppSpacing.s16),
        iconBeside: true,
        buttonGap: AppSpacing.s16,
        expandButton: false,
      ),
    };
    if (_isInline) {
      return AppStateReveal(animation: _inlineAnimation, child: body);
    }
    return body;
  }
}

class _StateScreenBody extends StatelessWidget {
  const _StateScreenBody({
    required this.icon,
    this.iconColor,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.fillHeight,
    required this.headerAnimation,
    required this.iconAnimation,
    required this.stepAnimations,
    required this.buttonAnimation,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final double? fillHeight;
  final Animation<double> headerAnimation;
  final Animation<double> iconAnimation;
  final List<Animation<double>> stepAnimations;
  final Animation<double> buttonAnimation;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s16,
        fillHeight != null
            ? AppSpacing.s16
            : context.topPadding + AppSpacing.s16,
        AppSpacing.s16,
        context.screenBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStateReveal(
            animation: headerAnimation,
            child: _StateHeader(
              icon: icon,
              iconColor: iconColor,
              iconSize: AppSpacing.s48,
              title: title,
              message: message,
              iconBeside: false,
              titleStyle: AppTextStyles.font20W700Primary(context),
              iconAnimation: iconAnimation,
            ),
          ),
          if (steps.isNotEmpty) ...[
            const AppGap(AppSpacing.s24),
            AppStateSteps(steps: steps, animations: stepAnimations),
          ],
          const Spacer(),
          if (buttonLabel != null) ...[
            const AppGap(AppSpacing.s24),
            AppStateReveal(
              animation: buttonAnimation,
              child: AppButton(
                label: buttonLabel!,
                onPressed: onPressed,
                isExpanded: true,
              ),
            ),
          ],
        ],
      ),
    );
    final height = fillHeight;
    if (height == null) return content;
    return SizedBox(height: height, child: content);
  }
}

class _StateCompact extends StatelessWidget {
  const _StateCompact({
    required this.icon,
    this.iconColor,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.secondaryButtonLabel,
    required this.onSecondaryPressed,
    required this.padding,
    required this.iconBeside,
    required this.buttonGap,
    required this.expandButton,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final EdgeInsetsGeometry padding;
  final bool iconBeside;
  final double buttonGap;
  final bool expandButton;

  @override
  Widget build(BuildContext context) {
    final buttonLabel = this.buttonLabel;
    final secondaryButtonLabel = this.secondaryButtonLabel;
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StateHeader(
            icon: icon,
            iconColor: iconColor,
            iconSize: iconBeside ? AppSpacing.icon40 : AppSpacing.s48,
            title: title,
            message: message,
            iconBeside: iconBeside,
            titleStyle: AppTextStyles.font16W700Primary(context),
          ),
          if (steps.isNotEmpty) ...[
            const AppGap(AppSpacing.s16),
            AppStateSteps(steps: steps),
          ],
          if (buttonLabel != null) ...[
            AppGap(buttonGap),
            if (expandButton)
              AppButton(
                label: buttonLabel,
                onPressed: onPressed,
                isExpanded: true,
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: AppButton(
                        label: buttonLabel,
                        onPressed: onPressed,
                      ),
                    ),
                    if (secondaryButtonLabel != null) ...[
                      const AppGap.horizontal(AppSpacing.s12),
                      Flexible(
                        child: AppButton(
                          label: secondaryButtonLabel,
                          variant: AppButtonVariant.text,
                          onPressed: onSecondaryPressed,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StateHeader extends StatelessWidget {
  const _StateHeader({
    required this.icon,
    required this.iconSize,
    this.iconColor,
    required this.title,
    required this.message,
    required this.iconBeside,
    required this.titleStyle,
    this.iconAnimation = kAlwaysCompleteAnimation,
  });

  final IconData icon;
  final double iconSize;
  final Color? iconColor;
  final String title;
  final String? message;
  final bool iconBeside;
  final TextStyle titleStyle;
  final Animation<double> iconAnimation;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final iconWidget = AnimatedBuilder(
      animation: iconAnimation,
      builder: (context, child) => Transform.scale(
        scale:
            AppConstants.iconScale85 +
            (AppConstants.p1 - AppConstants.iconScale85) * iconAnimation.value,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? context.colors.iconBrand,
      ),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: titleStyle),
        if (message != null) ...[
          const AppGap(AppSpacing.s8),
          Text(message, style: AppTextStyles.font14W500Secondary(context)),
        ],
      ],
    );
    if (iconBeside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconWidget,
          const AppGap.horizontal(AppSpacing.s12),
          Expanded(child: texts),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [iconWidget, const AppGap(AppSpacing.s16), texts],
    );
  }
}
