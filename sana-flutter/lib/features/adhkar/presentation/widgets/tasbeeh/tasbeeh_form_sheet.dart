import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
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
    // it is left to the GC instead of being disposed mid-animation. Seeded
    // from the initial values so a valid edit can save without a keystroke.
    // Disabled until the data is valid AND changed (header rule).
    final saveEnabled = ValueNotifier<bool>(false);

    Future<bool> submit(String text, int? target) async {
      final saved = await onSubmit(text, target);
      if (saved && context.mounted) context.pop();
      return saved;
    }

    Future<void> close(bool isDirty) async {
      if (!isDirty) {
        if (context.mounted) context.pop();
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
      if ((discard ?? false) && context.mounted) context.pop();
    }

    // Header X and system back share this path, so the discard
    // confirmation cannot be bypassed; a submit in flight blocks both.
    void requestClose() {
      final body = _TasbeehFormBody.instance;
      if (body?.isSubmitting ?? false) return;
      unawaited(close(body?.isDirty ?? false));
    }

    return AppBottomSheet.show<void>(
      context,
      title: title,
      closeTooltip: context.l10n.adhkarBack,
      saveText: context.l10n.save,
      saveEnabled: saveEnabled,
      onSave: () {
        final body = _TasbeehFormBody.instance;
        if (body == null) return;
        unawaited(body.submit());
      },
      onClose: requestClose,
      isDismissible: false,
      enableDrag: false,
      body: _TasbeehFormBody(
        saveEnabled: saveEnabled,
        initialText: initialText,
        initialTarget: initialTarget,
        existingTexts: existingTexts,
        onSubmit: submit,
        onCloseRequested: requestClose,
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
    required this.onCloseRequested,
  });

  /// The current sheet body, so the header save/close actions reach it.
  static _TasbeehFormBodyState? instance;

  final ValueNotifier<bool> saveEnabled;
  final String initialText;
  final int? initialTarget;
  final List<String> existingTexts;
  final Future<bool> Function(String text, int? target) onSubmit;

  /// Asks to close the sheet (system back), honoring the discard dialog.
  final VoidCallback onCloseRequested;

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

  bool _submitting = false;

  bool get isSubmitting => _submitting;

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

  void _refresh() {
    setState(
      () => widget.saveEnabled.value = !_submitting && _isValid && isDirty,
    );
  }

  Future<void> submit() async {
    if (_submitting || !_isValid) return;
    setState(() => _submitting = true);
    widget.saveEnabled.value = false;
    final saved = await widget.onSubmit(
      TasbeehValidators.normalizeText(_textController.text),
      int.tryParse(_targetController.text),
    );
    // On success the sheet is already popping: keep Save disabled through
    // the exit animation so a stray tap cannot submit (and pop) twice.
    if (!saved && mounted) {
      setState(() => _submitting = false);
      widget.saveEnabled.value = _isValid && isDirty;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Route the system back button through the same discard confirmation
    // as the header close; isDismissible alone does not stop it.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _submitting) return;
        widget.onCloseRequested();
      },
      child: Column(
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
            inputFormatters: AppInputFormatters.arabicText(
              maxLength: AdhkarLimits.tasbeehTextMax,
            ),
            onChanged: (_) => _refresh(),
          ),
          const AppGap(AppSpacing.s12),
          AppTextField(
            key: const ValueKey('tasbeeh_target_field'),
            controller: _targetController,
            labelText: context.l10n.tasbeehTargetLabel,
            keyboardType: TextInputType.number,
            errorText: _targetError,
            inputFormatters: AppInputFormatters.digits(
              maxLength: TasbeehValidators.targetMaxDigits,
            ),
            onChanged: (_) => _refresh(),
          ),
        ],
      ),
    );
  }
}
