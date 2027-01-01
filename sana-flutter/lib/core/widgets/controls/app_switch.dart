import 'package:flutter/material.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.switchKey,
    this.mergeSemantics = false,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Key? switchKey;
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) {
    final switchControl = Switch.adaptive(
      key: switchKey,
      value: value,
      onChanged: onChanged,
    );

    final text = label;
    if (text == null || text.isEmpty) return switchControl;

    final row = Row(
      children: [
        Expanded(
          child: Text(text, style: AppTextStyles.font14W700Primary(context)),
        ),
        switchControl,
      ],
    );
    return mergeSemantics ? MergeSemantics(child: row) : row;
  }
}
