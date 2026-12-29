import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.errorText,
    this.prefixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.isRequired = false,
    this.keyboardType,
    this.onChanged,
    this.validator,
    this.inputFormatters,
    this.maxLines,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? errorText;
  final IconData? prefixIcon;
  final bool obscureText;

  /// False shows the field locked (e.g. a built-in name that never changes).
  final bool enabled;

  /// True appends a red `*` after the label (spec Part 3: required fields).
  final bool isRequired;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.r16),
      borderSide: BorderSide(color: colors.dividerColor),
    );
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      obscureText: obscureText,
      enabled: enabled,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
      inputFormatters: inputFormatters,
      style: AppTextStyles.font14W500Primary(context),
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        // A widget label (unlike labelText) can mix styles, which the red
        // required mark needs; the decorator floats it the same way.
        label: isRequired && labelText != null
            ? Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: labelText),
                    TextSpan(
                      text: ' *',
                      style: AppTextStyles.font14W500Error(context),
                    ),
                  ],
                ),
              )
            : null,
        labelText: isRequired ? null : labelText,
        hintText: hintText,
        errorText: errorText,
        labelStyle: AppTextStyles.font14W500Secondary(context),
        hintStyle: AppTextStyles.font14W500Secondary(context),
        errorStyle: AppTextStyles.font12W700Error(context),
        counterStyle: AppTextStyles.font12W500Secondary(context),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        filled: true,
        fillColor: colors.secondaryScaffoldBackgroundColor,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(
            color: colors.borderBrand,
            width: AppSpacing.bw2,
          ),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(
            color: colors.errorText,
            width: AppSpacing.bw1,
          ),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(
            color: colors.errorText,
            width: AppSpacing.bw2,
          ),
        ),
        disabledBorder: border,
      ),
    );
  }
}
