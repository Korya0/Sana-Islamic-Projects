import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

/// Shared reading settings (spec Parts 1 and 5), reused by the home and the
/// reader: haptics and volume-button counting, then font-size controls with
/// a live preview. Purely presentational: the host owns persistence.
///
/// Changes are applied live inside the sheet; [onChanged] fires when a value
/// settles (slider released, switch toggled) and returns whether the host
/// saved it. A failed save reverts the control to the last saved value.
class AdhkarSettingsSheet extends StatefulWidget {
  const AdhkarSettingsSheet({
    required this.settings,
    required this.onChanged,
    super.key,
  });

  final ReadingSettings settings;
  final Future<bool> Function(ReadingSettings settings) onChanged;

  @override
  State<AdhkarSettingsSheet> createState() => _AdhkarSettingsSheetState();
}

class _AdhkarSettingsSheetState extends State<AdhkarSettingsSheet> {
  late ReadingSettings _settings = widget.settings;

  bool get _canCountWithVolume =>
      defaultTargetPlatform == TargetPlatform.android;

  Future<void> _apply(ReadingSettings settings, {bool persist = true}) async {
    final previous = _settings;
    setState(() => _settings = settings);
    if (!persist) return;
    final saved = await widget.onChanged(settings);
    if (!saved && mounted) setState(() => _settings = previous);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ToggleRow(
          toggleKey: const ValueKey('adhkar_haptics_toggle'),
          label: context.l10n.adhkarHapticsLabel,
          value: _settings.hapticsEnabled,
          onChanged: (value) =>
              unawaited(_apply(_settings.copyWith(hapticsEnabled: value))),
        ),
        const AppGap(AppSpacing.s8),
        _ToggleRow(
          toggleKey: const ValueKey('adhkar_volume_toggle'),
          label: context.l10n.adhkarVolumeCountingLabel,
          value: _settings.volumeCountingEnabled,
          onChanged: _canCountWithVolume
              ? (value) => unawaited(
                  _apply(_settings.copyWith(volumeCountingEnabled: value)),
                )
              : null,
        ),
        if (!_canCountWithVolume) ...[
          const AppGap(AppSpacing.s4),
          Text(
            context.l10n.adhkarVolumeCountingUnsupported,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
        const AppGap(AppSpacing.s16),
        const AppDivider(),
        const AppGap(AppSpacing.s16),
        Text(
          context.l10n.adhkarFontSizeLabel,
          style: AppTextStyles.font14W700Primary(context),
        ),
        Row(
          children: [
            Text(
              context.l10n.adhkarFontSample,
              style: AppTextStyles.font12W700Primary(context),
            ),
            Expanded(
              child: Slider(
                value: _settings.fontSizeStep.toDouble(),
                min: ReadingSettingsLimits.fontSizeStepMin.toDouble(),
                max: ReadingSettingsLimits.fontSizeStepMax.toDouble(),
                divisions:
                    ReadingSettingsLimits.fontSizeStepMax -
                    ReadingSettingsLimits.fontSizeStepMin,
                onChanged: (value) => unawaited(
                  _apply(
                    _settings.copyWith(fontSizeStep: value.round()),
                    persist: false,
                  ),
                ),
                onChangeEnd: (value) => unawaited(
                  _apply(_settings.copyWith(fontSizeStep: value.round())),
                ),
              ),
            ),
            Text(
              context.l10n.adhkarFontSample,
              style: AppTextStyles.font20W700Primary(context),
            ),
          ],
        ),
        const AppGap(AppSpacing.s8),
        Container(
          key: const ValueKey('adhkar_font_preview'),
          // Reserved for the largest step over three lines: the text renders
          // at its real size with room to spare (no scale-down, no clipping)
          // and the sheet never grows or shrinks across steps. It may only
          // grow under an extreme system text scale, never be cut.
          constraints: BoxConstraints(
            minHeight:
                MediaQuery.textScalerOf(context).scale(AppSpacing.f32) *
                AppConstants.lh18 *
                AppConstants.max3,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(AppSpacing.s8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.r12),
            border: Border.all(
              width: AppSpacing.bw1,
              color: context.colors.dividerColor,
            ),
          ),
          child: Text(
            context.l10n.adhkarFontPreview,
            textAlign: TextAlign.center,
            style: AppTextStyles.fontReadingW700Primary(
              context,
              AppSpacing.adhkarReadingFontSizes[_settings.fontSizeStep],
            ),
          ),
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.toggleKey,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key toggleKey;
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppTextStyles.font14W700Primary(context)),
        ),
        Switch.adaptive(key: toggleKey, value: value, onChanged: onChanged),
      ],
    );
  }
}
