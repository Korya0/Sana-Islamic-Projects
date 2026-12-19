import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';
import 'package:sana/features/adhkar/presentation/widgets/editor/editor_header.dart';

/// Full-screen zikr form (spec Part 3): the fixed-height scrolling text, an
/// optional virtue, and the optional target. A built-in original opens in
/// target-only mode. Saving reports the item to the owner; closing with
/// unsaved changes asks first.
class ZikrFormView extends StatefulWidget {
  const ZikrFormView({
    required this.initialItem,
    required this.isOriginal,
    required this.existingTexts,
    required this.onSaved,
    required this.onBackPressed,
    super.key,
  });

  /// The edited item, or null when creating.
  final AzkarItem? initialItem;

  /// A built-in original: only its target can change (spec Part 3).
  final bool isOriginal;

  /// Sibling texts of the owning category, for duplicate validation.
  final List<String> existingTexts;

  final ValueChanged<AzkarItem> onSaved;
  final VoidCallback onBackPressed;

  @override
  State<ZikrFormView> createState() => _ZikrFormViewState();
}

class _ZikrFormViewState extends State<ZikrFormView> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.initialItem?.text ?? '',
  );
  late final TextEditingController _virtueController = TextEditingController(
    text: widget.initialItem?.description ?? '',
  );
  late final TextEditingController _targetController = TextEditingController(
    text: widget.initialItem?.targetCount.toString() ?? '',
  );

  bool _submitted = false;

  @override
  void dispose() {
    _textController.dispose();
    _virtueController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      TasbeehValidators.isValidText(
        _textController.text,
        existing: widget.existingTexts,
      ) &&
      TasbeehValidators.isValidTarget(int.tryParse(_targetController.text));

  /// Live message under the text field; null while empty or valid.
  String? get _textError {
    final text = _textController.text;
    if (text.isEmpty) return null;
    if (!TasbeehValidators.hasEnoughLetters(text)) {
      return context.l10n.textTooShort;
    }
    if (TasbeehValidators.isDuplicate(text, widget.existingTexts)) {
      return context.l10n.textDuplicate;
    }
    return null;
  }

  /// Live message under the target field; null while empty or valid.
  String? get _targetError {
    final text = _targetController.text;
    if (text.isEmpty) return null;
    if (!TasbeehValidators.isValidTarget(int.tryParse(text))) {
      return context.l10n.targetInvalid(
        AppNumberFormatter.grouped(AdhkarLimits.countCap),
      );
    }
    return null;
  }

  bool get _isDirty {
    final initial = widget.initialItem;
    if (initial == null) {
      return _textController.text.isNotEmpty ||
          _virtueController.text.isNotEmpty ||
          _targetController.text.isNotEmpty;
    }
    return _textController.text != initial.text ||
        _virtueController.text != (initial.description ?? '') ||
        _targetController.text != initial.targetCount.toString();
  }

  void _submit() {
    if (_submitted || !_isValid) return;
    _submitted = true;
    final virtue = ArabicText.normalize(_virtueController.text);
    widget.onSaved(
      AzkarItem(
        id: widget.initialItem?.id ?? 0,
        text: ArabicText.normalize(_textController.text),
        description: widget.isOriginal
            ? widget.initialItem?.description
            : (virtue.isEmpty ? null : virtue),
        targetCount: int.tryParse(_targetController.text) ?? 1,
      ),
    );
  }

  Future<void> _handleClose() async {
    if (!_isDirty) {
      widget.onBackPressed();
      return;
    }
    final discard = await AppDialog.show(
      context,
      title: context.l10n.discardChangesTitle,
      content: Text(
        context.l10n.discardChangesMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      outlineLabel: context.l10n.discardChangesCancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: context.l10n.discardChangesConfirm,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.discardChangesCancel,
    );
    if ((discard ?? false) && mounted) widget.onBackPressed();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleClose();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: context.screenPaddingX,
              end: context.screenPaddingX,
            ),
            child: Column(
              children: [
                EditorHeader(
                  title: widget.initialItem == null
                      ? context.l10n.zikrFormCreateTitle
                      : context.l10n.zikrFormEditTitle,
                  canSave: _isValid && _isDirty && !_submitted,
                  saveButtonKey: const ValueKey('zikr_form_save'),
                  onBackPressed: _handleClose,
                  onSavePressed: _submit,
                ),
                const AppGap(AppSpacing.s12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          key: const ValueKey('zikr_form_text_field'),
                          controller: _textController,
                          labelText: context.l10n.zikrFormTextLabel,
                          isRequired: true,
                          enabled: !widget.isOriginal,
                          maxLines: AppConstants.max5,
                          minLines: AppConstants.max5,
                          errorText: _textError,
                          inputFormatters: AppInputFormatters.arabicText(
                            maxLength: AdhkarLimits.tasbeehTextMax,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const AppGap(AppSpacing.s12),
                        if (!widget.isOriginal) ...[
                          AppTextField(
                            key: const ValueKey('zikr_form_virtue_field'),
                            controller: _virtueController,
                            labelText: context.l10n.zikrFormVirtueLabel,
                            maxLines: AppConstants.max3,
                            minLines: AppConstants.max3,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(
                                AdhkarLimits.tasbeehTextMax,
                              ),
                            ],
                            onChanged: (_) => setState(() {}),
                          ),
                          const AppGap(AppSpacing.s12),
                        ],
                        AppTextField(
                          key: const ValueKey('zikr_form_target_field'),
                          controller: _targetController,
                          labelText: context.l10n.zikrFormTargetLabel,
                          keyboardType: TextInputType.number,
                          errorText: _targetError,
                          inputFormatters: AppInputFormatters.digits(
                            maxLength: TasbeehValidators.targetMaxDigits,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        // The navigation-bar inset rides inside the scroll,
                        // after the last field, so nothing clips under it.
                        SizedBox(height: context.screenBottom),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
