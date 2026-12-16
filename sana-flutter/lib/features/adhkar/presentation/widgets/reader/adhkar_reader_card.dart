import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';

/// One focused zikr card in the reader (spec Part 1): copy chip at the top
/// side, optional audio control, centered text that scrolls inside the card,
/// and the virtue section under a divider.
class AdhkarReaderCard extends StatelessWidget {
  const AdhkarReaderCard({
    required this.text,
    required this.fontSize,
    this.virtue,
    this.hasAudio = false,
    this.isPlaying = false,
    this.onCopyPressed,
    this.onPlaybackPressed,
    super.key,
  });

  final String text;
  final double fontSize;
  final String? virtue;
  final bool hasAudio;
  final bool isPlaying;
  final VoidCallback? onCopyPressed;
  final VoidCallback? onPlaybackPressed;

  @override
  Widget build(BuildContext context) {
    final trimmedVirtue = virtue?.trim();
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _CardAction(
                key: const ValueKey('adhkar_copy_chip'),
                icon: AppIcons.copy,
                semanticLabel: context.l10n.adhkarCopy,
                onPressed: onCopyPressed,
              ),
              const AppGap.horizontal(AppSpacing.s8),
              if (hasAudio)
                _CardAction(
                  key: const ValueKey('adhkar_playback_chip'),
                  icon: isPlaying ? AppIcons.pause : AppIcons.play,
                  semanticLabel: isPlaying
                      ? context.l10n.adhkarPauseAudio
                      : context.l10n.adhkarPlayAudio,
                  onPressed: onPlaybackPressed,
                ),
            ],
          ),
          const AppGap(AppSpacing.s8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.fontReadingW700Primary(
                            context,
                            fontSize,
                          ),
                        ),
                        if (trimmedVirtue != null &&
                            trimmedVirtue.isNotEmpty) ...[
                          const AppGap(AppSpacing.s24),
                          const AppDivider(),
                          const AppGap(AppSpacing.s12),
                          Text(
                            context.l10n.adhkarVirtue,
                            textAlign: TextAlign.start,
                            style: AppTextStyles.font14W700Brand(context),
                          ),
                          const AppGap(AppSpacing.s4),
                          Text(
                            trimmedVirtue,
                            textAlign: TextAlign.start,
                            style: AppTextStyles.font14W500Secondary(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: AppPressable(
        onPressed: onPressed,
        child: SizedBox(
          width: AppConstants.tap48,
          height: AppConstants.tap48,
          child: Icon(
            icon,
            size: AppSpacing.icon20,
            color: context.colors.iconNeutral,
          ),
        ),
      ),
    );
  }
}
