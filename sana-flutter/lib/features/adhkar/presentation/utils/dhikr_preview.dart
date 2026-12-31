import 'package:sana/core/utils/helpers/arabic_text.dart';

/// First [words] words of [text] with an ellipsis when it was cut, for the
/// prev/next labels and the goal dialog. Whitespace is collapsed first.
String dhikrPreview(String text, {int words = 2}) {
  final normalized = ArabicText.normalize(text);
  if (normalized.isEmpty || words < 1) return normalized;
  var seen = 0;
  for (var index = 0; index < normalized.length; index++) {
    if (normalized[index] != ' ') continue;
    seen++;
    if (seen == words) return '${normalized.substring(0, index)}…';
  }
  return normalized;
}
