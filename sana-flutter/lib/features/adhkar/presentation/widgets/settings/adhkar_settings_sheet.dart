import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

/// Shared reading settings (spec Parts 1 and 5), reused by the home and the
/// reader: haptics and volume-button counting, then font-size controls with
/// a live preview. Purely presentational: the host owns persistence.
///
/// Changes are applied live inside the sheet; [onChanged] fires when a value
/// settles (slider released, switch toggled) so the host can save it.
class AdhkarSettingsSheet extends StatefulWidget {
  const AdhkarSettingsSheet({
    required this.settings,
    required this.onChanged,
    super.key,
  });

  final ReadingSettings settings;
  final ValueChanged<ReadingSettings> onChanged;

  @override
  State<AdhkarSettingsSheet> createState() => _AdhkarSettingsSheetState();
}

class _AdhkarSettingsSheetState extends State<AdhkarSettingsSheet> {
  late ReadingSettings _settings = widget.settings;

  bool get _canCountWithVolume =>
      defaultTargetPlatform == TargetPlatform.android;

  void _apply(ReadingSettings settings, {bool persist = true}) {
    setState(() => _settings = settings);
    if (persist) widget.onChanged(settings);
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
              _apply(_settings.copyWith(hapticsEnabled: value)),
        ),
        const AppGap(AppSpacing.s8),
        _ToggleRow(
          toggleKey: const ValueKey('adhkar_volume_toggle'),
          label: context.l10n.adhkarVolumeCountingLabel,
          value: _settings.volumeCountingEnabled,
          onChanged: _canCountWithVolume
              ? (value) =>
                    _apply(_settings.copyWith(volumeCountingEnabled: value))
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
                min: AppSpacing.adhkarFontSizeStepMin.toDouble(),
                max: AppSpacing.adhkarFontSizeStepMax.toDouble(),
                divisions:
                    AppSpacing.adhkarFontSizeStepMax -
                    AppSpacing.adhkarFontSizeStepMin,
                onChanged: (value) => _apply(
                  _settings.copyWith(fontSizeStep: value.round()),
                  persist: false,
                ),
                onChangeEnd: (value) =>
                    _apply(_settings.copyWith(fontSizeStep: value.round())),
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
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: AppSpacing.h52),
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
