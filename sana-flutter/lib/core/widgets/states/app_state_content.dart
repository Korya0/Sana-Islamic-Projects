import 'package:flutter/material.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_entrance_sequence.dart';
import 'package:sana/core/widgets/animations/app_fade_slide.dart';
import 'package:sana/core/widgets/animations/app_scale_in.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/states/app_state_steps.dart';

enum AppStateVariant { screen, sheet, dialog, inline }

class AppStateContent extends StatelessWidget {
  const AppStateContent({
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

  /// Inline error state with retry: the danger icon, [title] (the shared
  /// error title by default), an optional [message], and the retry action
  /// ([retryLabel] by default).
  factory AppStateContent.error(
    BuildContext context, {
    required VoidCallback onRetry,
    String? message,
    String? title,
    String? retryLabel,
    Key? key,
  }) {
    return AppStateContent(
      key: key,
      icon: AppIcons.error,
      iconColor: context.colors.errorText,
      title: title ?? context.l10n.stateErrorTitle,
      message: message,
      buttonLabel: retryLabel ?? context.l10n.stateRetry,
      onPressed: onRetry,
      variant: AppStateVariant.inline,
    );
  }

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
  Widget build(BuildContext context) {
    return switch (variant) {
      AppStateVariant.screen => AppEntranceSequence(
        stepCount: steps.length,
        hasButton: buttonLabel != null,
        animated: true,
        inline: false,
        builder: (context, animations) => _StateScreenBody(
          icon: icon,
          iconColor: iconColor,
          title: title,
          message: message,
          steps: steps,
          buttonLabel: buttonLabel,
          onPressed: onPressed,
          fillHeight: fillHeight,
          headerAnimation: animations.header,
          iconAnimation: animations.icon,
          stepAnimations: animations.steps,
          buttonAnimation: animations.button,
        ),
      ),
      AppStateVariant.sheet => _StateCompact(
        icon: icon,
        iconColor: iconColor,
        title: title,
        message: message,
        steps: steps,
        buttonLabel: buttonLabel,
        onPressed: onPressed,
        secondaryButtonLabel: secondaryButtonLabel,
        onSecondaryPressed: onSecondaryPressed,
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
        icon: icon,
        iconColor: iconColor,
        title: title,
        message: message,
        steps: steps,
        buttonLabel: buttonLabel,
        onPressed: onPressed,
        secondaryButtonLabel: secondaryButtonLabel,
        onSecondaryPressed: onSecondaryPressed,
        padding: const EdgeInsets.all(AppSpacing.s20),
        iconBeside: true,
        buttonGap: AppSpacing.s20,
        expandButton: true,
      ),
      AppStateVariant.inline => AppEntranceSequence(
        stepCount: steps.length,
        hasButton: buttonLabel != null,
        animated: false,
        inline: true,
        builder: (context, animations) => AppFadeSlide(
          animation: animations.inline,
          child: _StateCompact(
            icon: icon,
            iconColor: iconColor,
            title: title,
            message: message,
            steps: steps,
            buttonLabel: buttonLabel,
            onPressed: onPressed,
            secondaryButtonLabel: secondaryButtonLabel,
            onSecondaryPressed: onSecondaryPressed,
            padding: const EdgeInsets.all(AppSpacing.s16),
            iconBeside: true,
            buttonGap: AppSpacing.s16,
            expandButton: false,
          ),
        ),
      ),
    };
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
          AppFadeSlide(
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
            AppFadeSlide(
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
    this.iconColor,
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
    final iconWidget = AppScaleIn(
      animation: iconAnimation,
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? context.colors.iconBrand,
      ),
    );
    final titleWidget = Text(title, style: titleStyle);
    final messageWidgets = message == null
        ? const <Widget>[]
        : <Widget>[
            const AppGap(AppSpacing.s8),
            Text(message, style: AppTextStyles.font14W500Secondary(context)),
          ];
    if (iconBeside) {
      // Icon beside the title only; message and actions stack below.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              iconWidget,
              const AppGap.horizontal(AppSpacing.s12),
              Expanded(child: titleWidget),
            ],
          ),
          ...messageWidgets,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        iconWidget,
        const AppGap(AppSpacing.s16),
        titleWidget,
        ...messageWidgets,
      ],
    );
  }
}
