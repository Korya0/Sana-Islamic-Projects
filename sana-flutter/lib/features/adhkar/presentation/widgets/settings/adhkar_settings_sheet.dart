import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/utils/reading_font_sizes.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_bordered_container.dart';
import 'package:sana/features/adhkar/presentation/widgets/common/adhkar_switch_row.dart';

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

  /// Opens the settings sheet, saving each change through [onSave] and
  /// toasting any failure (the sheet reverts the control on `false`).
  static Future<void> show(
    BuildContext context, {
    required ReadingSettings settings,
    required Future<Result<void>> Function(ReadingSettings settings) onSave,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarSettingsTitle,
      closeTooltip: context.l10n.adhkarBack,
      body: AdhkarSettingsSheet(
        settings: settings,
        onChanged: (changed) async {
          final result = await onSave(changed);
          if (result is FailureResult<void>) {
            if (context.mounted) AppToast.showError(context, result.failure);
            return false;
          }
          return true;
        },
      ),
    );
  }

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
        AdhkarSwitchRow(
          switchKey: const ValueKey('adhkar_haptics_toggle'),
          label: context.l10n.adhkarHapticsLabel,
          value: _settings.hapticsEnabled,
          onChanged: (value) =>
              unawaited(_apply(_settings.copyWith(hapticsEnabled: value))),
        ),
        const AppGap(AppSpacing.s8),
        AdhkarSwitchRow(
          switchKey: const ValueKey('adhkar_volume_toggle'),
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
        const AppGap(AppSpacing.s8),
        AdhkarSwitchRow(
          switchKey: const ValueKey('adhkar_count_cooldown_toggle'),
          label: context.l10n.adhkarCountCooldownLabel,
          value: _settings.countCooldownEnabled,
          onChanged: (value) => unawaited(
            _apply(_settings.copyWith(countCooldownEnabled: value)),
          ),
        ),
        const AppGap(AppSpacing.s12),
        const AppDivider(),
        const AppGap(AppSpacing.s12),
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
              style: AppTextStyles.font16W700Primary(context),
            ),
          ],
        ),
        const AppGap(AppSpacing.s8),
        AdhkarBorderedContainer(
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
          borderRadius: AppRadius.r12,
          child: Text(
            context.l10n.adhkarFontPreview,
            textAlign: TextAlign.center,
            style: AppTextStyles.fontReadingW700Primary(
              context,
              ReadingFontSizes.scale[_settings.fontSizeStep],
            ),
          ),
        ),
      ],
    );
  }
}
