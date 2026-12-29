import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/services/share/image_share_export_service.dart';
import 'package:sana/core/services/share/image_share_layout_result.dart';
import 'package:sana/core/services/share/image_share_renderer.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';

/// Reusable bottom-sheet body for sharing a rendered card as a PNG image.
class ImageShareSheet extends StatefulWidget {
  const ImageShareSheet({
    super.key,
    required this.initialIsDark,
    required this.fileName,
    required this.layout,
    required this.cardBuilder,
    this.exportService,
    this.renderer,
    this.title,
  });

  final bool initialIsDark;
  final String fileName;
  final ImageShareLayoutResult layout;
  final Widget Function({required double fontSize, required bool isDark})
  cardBuilder;
  final ImageShareExportService? exportService;
  final ImageShareRenderer? renderer;
  final String? title;

  static Future<void> show(
    BuildContext context, {
    required String fileName,
    required bool initialIsDark,
    required ImageShareLayoutResult layout,
    required Widget Function({required double fontSize, required bool isDark})
    cardBuilder,
    String? title,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: title ?? context.l10n.imageShareSheetTitle,
      closeTooltip: context.l10n.close,
      body: ImageShareSheet(
        initialIsDark: initialIsDark,
        fileName: fileName,
        layout: layout,
        cardBuilder: cardBuilder,
        title: title,
      ),
    );
  }

  @override
  State<ImageShareSheet> createState() => _ImageShareSheetState();
}

class _ImageShareSheetState extends State<ImageShareSheet> {
  final GlobalKey _captureKey = GlobalKey();
  late final ImageShareExportService _exportService;
  late final ImageShareRenderer _renderer;
  late bool _isDark;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _exportService = widget.exportService ?? SharePlusImageExportService();
    _renderer = widget.renderer ?? ImageShareRenderer();
    _isDark = widget.initialIsDark;
  }

  Future<void> _share() async {
    if (_isExporting || !widget.layout.fitsFrame) return;
    setState(() => _isExporting = true);
    final captured = await _renderer.capturePng(_captureKey);
    if (!mounted) return;
    switch (captured) {
      case FailureResult(:final failure):
        setState(() => _isExporting = false);
        AppToast.showError(context, failure);
        return;
      case Success(value: final bytes):
        final result = await _exportService.sharePng(
          pngBytes: bytes,
          fileName: widget.fileName,
        );
        if (!mounted) return;
        switch (result) {
          case Success():
            Navigator.of(context).pop();
          case FailureResult(:final failure):
            setState(() => _isExporting = false);
            AppToast.showError(context, failure);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canShare = widget.layout.fitsFrame && !_isExporting;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: ImageShareConstants.previewMaxHeight,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.r16),
              child: FittedBox(
                fit: BoxFit.contain,
                child: RepaintBoundary(
                  key: _captureKey,
                  child: Theme(
                    data: _isDark ? AppTheme.dark() : AppTheme.light(),
                    child: Builder(
                      builder: (context) => widget.cardBuilder(
                        fontSize: widget.layout.fontSize,
                        isDark: _isDark,
                      ),
                    ),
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
                label: l10n.quranShareThemeLight,
                isSelected: !_isDark,
                onPressed: () => setState(() => _isDark = false),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: _ThemeChoiceTile(
                label: l10n.quranShareThemeDark,
                isSelected: _isDark,
                onPressed: () => setState(() => _isDark = true),
              ),
            ),
          ],
        ),
        if (!widget.layout.fitsFrame) ...[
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
          isLoading: _isExporting,
          onPressed: canShare ? () => unawaited(_share()) : null,
        ),
      ],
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
