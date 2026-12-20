import 'package:flutter/material.dart';

import 'package:sana/core/theme/fonts/app_text_styles.dart';

/// Label + switch row shared by the reading settings sheet and the
/// tasbeeh reminder section. [mergeSemantics] folds label and switch into
/// one screen-reader stop (used where the switch is the row's only action
/// with a text label).
class AdhkarSwitchRow extends StatelessWidget {
  const AdhkarSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.switchKey,
    this.mergeSemantics = false,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Key? switchKey;
  final bool mergeSemantics;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Expanded(
          child: Text(label, style: AppTextStyles.font14W700Primary(context)),
        ),
        Switch.adaptive(key: switchKey, value: value, onChanged: onChanged),
      ],
    );
    return mergeSemantics ? MergeSemantics(child: row) : row;
  }
}
