import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_form_validation.dart';

/// Add/edit zikr form (spec Part 3), a bottom sheet like the tasbeeh form:
/// the fixed-height scrolling text and the optional target (empty counts
/// freely up to the shared cap). The virtue is not editable. A built-in
/// original opens target-only. Returns the saved item, or null on close.
abstract final class ZikrFormSheet {
  static Future<AzkarItem?> show(
    BuildContext context, {
    AzkarItem? initialItem,
    bool isOriginal = false,
    List<String> existingTexts = const [],
  }) {
    final saveEnabled = ValueNotifier<bool>(false);
    final bodyKey = GlobalKey<_ZikrFormBodyState>();
    return AppBottomSheet.show<AzkarItem>(
      context,
      title: initialItem == null
          ? context.l10n.zikrFormCreateTitle
          : context.l10n.zikrFormEditTitle,
      closeTooltip: context.l10n.adhkarBack,
      saveText: context.l10n.save,
      saveKey: const ValueKey('zikr_form_save'),
      saveEnabled: saveEnabled,
      onSave: () => bodyKey.currentState?.submit(),
      onClose: () => unawaited(bodyKey.currentState?.requestClose()),
      isDismissible: false,
      enableDrag: false,
      body: _ZikrFormBody(
        key: bodyKey,
        saveEnabled: saveEnabled,
        initialItem: initialItem,
        isOriginal: isOriginal,
        existingTexts: existingTexts,
      ),
    );
  }
}

class _ZikrFormBody extends StatefulWidget {
  const _ZikrFormBody({
    required this.saveEnabled,
    required this.initialItem,
    required this.isOriginal,
    required this.existingTexts,
    super.key,
  });

  final ValueNotifier<bool> saveEnabled;
  final AzkarItem? initialItem;
  final bool isOriginal;
  final List<String> existingTexts;

  @override
  State<_ZikrFormBody> createState() => _ZikrFormBodyState();
}

class _ZikrFormBodyState extends State<_ZikrFormBody> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.initialItem?.text ?? '',
  );
  late final TextEditingController _targetController = TextEditingController(
    text: widget.initialItem?.targetCount.toString() ?? '',
  );

  bool _submitted = false;

  @override
  void dispose() {
    _textController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  bool get _isValid => isValidDhikrForm(
    text: _textController.text,
    targetText: _targetController.text,
    existingTexts: widget.existingTexts,
  );

  String? get _textError =>
      dhikrTextError(context, _textController.text, widget.existingTexts);

  String? get _targetError => dhikrTargetError(context, _targetController.text);

  bool get _isDirty {
    final initial = widget.initialItem;
    final initialTarget = initial?.targetCount.toString() ?? '';
    if (initial == null) {
      return _textController.text.isNotEmpty ||
          _targetController.text.isNotEmpty;
    }
    return _textController.text != initial.text ||
        _targetController.text != initialTarget;
  }

  void _refresh() {
    setState(() {
      widget.saveEnabled.value = !_submitted && _isValid && _isDirty;
    });
  }

  void submit() {
    if (_submitted || !_isValid) return;
    _submitted = true;
    widget.saveEnabled.value = false;
    Navigator.pop(
      context,
      AzkarItem(
        id: widget.initialItem?.id ?? 0,
        text: ArabicText.normalize(_textController.text),
        // The virtue is not edited here; an existing one is kept.
        description: widget.initialItem?.description,
        // An empty target counts freely up to the shared cap.
        targetCount:
            int.tryParse(_targetController.text) ?? AdhkarLimits.countCap,
      ),
    );
  }

  Future<void> requestClose() async {
    if (_submitted) return;
    if (!_isDirty) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final discard = await AppDialog.showDiscardConfirm(context);
    if (discard && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(requestClose());
      },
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
              onChanged: (_) => _refresh(),
            ),
            const AppGap(AppSpacing.s12),
            AppTextField(
              key: const ValueKey('zikr_form_target_field'),
              controller: _targetController,
              labelText: context.l10n.zikrFormTargetLabel,
              keyboardType: TextInputType.number,
              errorText: _targetError,
              inputFormatters: AppInputFormatters.digits(
                maxLength: TasbeehValidators.targetMaxDigits,
              ),
              onChanged: (_) => _refresh(),
            ),
          ],
        ),
      ),
    );
  }
}
