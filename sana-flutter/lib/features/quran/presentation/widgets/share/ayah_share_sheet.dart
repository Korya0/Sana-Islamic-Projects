import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/presentation/cubits/ayah_share/ayah_share_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/ayah_share/ayah_share_state.dart';
import 'package:sana/features/quran/presentation/widgets/share/ayah_share_card.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/services/ayah_share_export_service.dart';
import 'package:sana/features/quran/services/ayah_share_measurer.dart';
import 'package:sana/features/quran/services/ayah_share_renderer.dart';

/// Bottom-sheet body showing a live single-image preview, light/dark toggle,
/// smart overflow warning, and PNG share button.
class AyahShareSheet extends StatefulWidget {
  const AyahShareSheet({
    super.key,
    required this.items,
    required this.initialIsDark,
    this.exportService,
    this.renderer,
    this.measurer = const AyahShareMeasurer(),
  });

  final List<AyahShareItem> items;
  final bool initialIsDark;
  final AyahShareExportService? exportService;
  final AyahShareRenderer? renderer;
  final AyahShareMeasurer measurer;

  /// Opens the single-image ayah share preview sheet.
  static Future<void> show(
    BuildContext context, {
    required List<AyahShareItem> items,
    required bool initialIsDark,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: context.l10n.quranShareSheetTitle,
      closeTooltip: context.l10n.close,
      body: AyahShareSheet(items: items, initialIsDark: initialIsDark),
    );
  }

  @override
  State<AyahShareSheet> createState() => _AyahShareSheetState();
}

class _AyahShareSheetState extends State<AyahShareSheet> {
  final GlobalKey _captureKey = GlobalKey();
  late final AyahShareExportService _exportService;
  late final AyahShareRenderer _renderer;

  @override
  void initState() {
    super.initState();
    final logger = getIt.isRegistered<AppLogger>()
        ? getIt<AppLogger>()
        : AppLogger();
    _exportService =
        widget.exportService ?? SharePlusAyahExportService(logger: logger);
    _renderer = widget.renderer ?? AyahShareRenderer(logger: logger);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AyahShareCubit(
        items: widget.items,
        initialIsDark: widget.initialIsDark,
        exportService: _exportService,
        measurer: widget.measurer,
      ),
      child: BlocConsumer<AyahShareCubit, AyahShareState>(
        listenWhen: (previous, current) =>
            previous is! AyahShareFailed && current is AyahShareFailed ||
            current is AyahShareExported,
        listener: (context, state) {
          switch (state) {
            case AyahShareFailed():
              AppToast.showError(context, state.failure);
            case AyahShareExported():
              Navigator.of(context).pop();
            case AyahSharePreview() || AyahShareExporting():
              break;
          }
        },
        builder: (context, state) {
          final l10n = context.l10n;
          final isExporting = state is AyahShareExporting;
          final canShare = state.layout.fitsFrame && !isExporting;
          final first = state.items.isNotEmpty ? state.items.first : null;
          final fileName = first == null
              ? '${l10n.quranShareFilePrefix}${QuranShareKeys.pngExtension}'
              : '${l10n.quranShareFilePrefix}_${first.surahNumber}_${first.ayahNumber}${QuranShareKeys.pngExtension}';

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: QuranShareKeys.previewMaxHeight,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.r16),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: RepaintBoundary(
                        key: _captureKey,
                        child: AyahShareCard(
                          items: state.items,
                          fontSize: state.layout.fontSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: _ThemeChoiceTile(
                      label: l10n.themeModeLight,
                      isSelected: !state.isDark,
                      onPressed: () =>
                          context.read<AyahShareCubit>().setDarkMode(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: _ThemeChoiceTile(
                      label: l10n.themeModeDark,
                      isSelected: state.isDark,
                      onPressed: () =>
                          context.read<AyahShareCubit>().setDarkMode(true),
                    ),
                  ),
                ],
              ),
              if (!state.layout.fitsFrame) ...[
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.quranShareOverflowWarning,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font12W700Error(context),
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              AppButton(
                label: l10n.quranShareAction,
                isExpanded: true,
                isLoading: isExporting,
                onPressed: canShare
                    ? () => unawaited(
                        context.read<AyahShareCubit>().shareImage(
                          capturePng: () => _renderer.capturePng(_captureKey),
                          fileName: fileName,
                        ),
                      )
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeChoiceTile extends StatelessWidget {
  const _ThemeChoiceTile({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onPressed: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.tap48),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? colors.surfaceSelected
              : colors.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.r12),
          border: Border.all(
            color: isSelected ? colors.borderBrand : colors.dividerColor,
            width: isSelected ? AppSpacing.bw1_5 : AppSpacing.bw1,
          ),
        ),
        child: Text(
          label,
          maxLines: AppConstants.max1,
          style: isSelected
              ? AppTextStyles.font14W700Brand(context)
              : AppTextStyles.font14W500Secondary(context),
        ),
      ),
    );
  }
}
