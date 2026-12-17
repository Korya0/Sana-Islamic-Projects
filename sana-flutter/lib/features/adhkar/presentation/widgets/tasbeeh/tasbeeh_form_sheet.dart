import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/presentation/utils/tasbeeh_form_formatters.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';

/// Create/edit tasbeeh form (spec Part 2): a fixed-height text field that
/// scrolls inside, whitespace collapsed on save, and a header save action
/// enabled only while the fields are valid. Closing with unsaved changes
/// asks for confirmation.
abstract final class TasbeehFormSheet {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required Future<bool> Function(String text, int? target) onSubmit,
    String initialText = '',
    int? initialTarget,
    List<String> existingTexts = const [],
  }) {
    // The header listens to this until the sheet's exit animation ends, so
    // it is left to the GC instead of being disposed mid-animation.
    final saveEnabled = ValueNotifier<bool>(false);

    Future<void> submit(String text, int? target) async {
      final saved = await onSubmit(text, target);
      if (saved && context.mounted) context.pop();
    }

    Future<void> close(bool isDirty) async {
      if (!isDirty) {
        if (context.mounted) context.pop();
        return;
      }
      final discard = await AppDialog.show(
        context,
        title: context.l10n.tasbeehDiscardTitle,
        content: Text(
          context.l10n.tasbeehDiscardMessage,
          style: AppTextStyles.font14W500Secondary(context),
        ),
        outlineLabel: context.l10n.tasbeehDiscardCancel,
        onOutlinePressed: () => context.pop(false),
        primaryLabel: context.l10n.tasbeehDiscardConfirm,
        onPrimaryPressed: () => context.pop(true),
        closeTooltip: context.l10n.tasbeehDiscardCancel,
      );
      if ((discard ?? false) && context.mounted) context.pop();
    }

    return AppBottomSheet.show<void>(
      context,
      title: title,
      closeTooltip: context.l10n.adhkarBack,
      saveText: context.l10n.tasbeehSave,
      saveEnabled: saveEnabled,
      onSave: () {
        final body = _TasbeehFormBody.instance;
        if (body == null) return;
        unawaited(body.submit());
      },
      onClose: () {
        final body = _TasbeehFormBody.instance;
        unawaited(close(body?.isDirty ?? false));
      },
      isDismissible: false,
      enableDrag: false,
      body: _TasbeehFormBody(
        saveEnabled: saveEnabled,
        initialText: initialText,
        initialTarget: initialTarget,
        existingTexts: existingTexts,
        onSubmit: submit,
      ),
    );
  }
}

class _TasbeehFormBody extends StatefulWidget {
  const _TasbeehFormBody({
    required this.saveEnabled,
    required this.initialText,
    required this.initialTarget,
    required this.existingTexts,
    required this.onSubmit,
  });

  /// The current sheet body, so the header save/close actions reach it.
  static _TasbeehFormBodyState? instance;

  final ValueNotifier<bool> saveEnabled;
  final String initialText;
  final int? initialTarget;
  final List<String> existingTexts;
  final Future<void> Function(String text, int? target) onSubmit;

  @override
  State<_TasbeehFormBody> createState() => _TasbeehFormBodyState();
}

class _TasbeehFormBodyState extends State<_TasbeehFormBody> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.initialText,
  );
  late final TextEditingController _targetController = TextEditingController(
    text: widget.initialTarget?.toString() ?? '',
  );

  bool get isDirty =>
      _textController.text != widget.initialText ||
      _targetController.text != (widget.initialTarget?.toString() ?? '');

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
      return context.l10n.tasbeehTextTooShort;
    }
    if (TasbeehValidators.isDuplicate(text, widget.existingTexts)) {
      return context.l10n.tasbeehTextDuplicate;
    }
    return null;
  }

  /// Live message under the target field; null while empty or valid.
  String? get _targetError {
    final text = _targetController.text;
    if (text.isEmpty) return null;
    if (!TasbeehValidators.isValidTarget(int.tryParse(text))) {
      return context.l10n.tasbeehTargetInvalid;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _TasbeehFormBody.instance = this;
  }

  @override
  void dispose() {
    if (identical(_TasbeehFormBody.instance, this)) {
      _TasbeehFormBody.instance = null;
    }
    _textController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => widget.saveEnabled.value = _isValid);

  Future<void> submit() async {
    if (!_isValid) return;
    await widget.onSubmit(
      TasbeehValidators.normalizeText(_textController.text),
      int.tryParse(_targetController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          key: const ValueKey('tasbeeh_text_field'),
          controller: _textController,
          labelText: context.l10n.tasbeehTextLabel,
          maxLines: AppConstants.max5,
          minLines: AppConstants.max5,
          errorText: _textError,
          inputFormatters: TasbeehFormFormatters.text,
          onChanged: (_) => _refresh(),
        ),
        const AppGap(AppSpacing.s12),
        AppTextField(
          key: const ValueKey('tasbeeh_target_field'),
          controller: _targetController,
          labelText: context.l10n.tasbeehTargetLabel,
          keyboardType: TextInputType.number,
          errorText: _targetError,
          inputFormatters: TasbeehFormFormatters.target,
          onChanged: (_) => _refresh(),
        ),
      ],
    );
  }
}
