import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/formatters/app_input_formatters.dart';

void main() {
  TextEditingValue apply(List<TextInputFormatter> formatters, String input) {
    var value = TextEditingValue(
      text: input,
      selection: TextSelection.collapsed(offset: input.length),
    );
    const empty = TextEditingValue();
    for (final formatter in formatters) {
      value = formatter.formatEditUpdate(empty, value);
    }
    return value;
  }

  test('arabicText keeps Arabic only and respects the cap', () {
    final formatters = AppInputFormatters.arabicText(maxLength: 4);

    expect(apply(formatters, 'سبحان').text, 'سبحا');
    // Latin letters and Arabic-Indic digits drop; the two spaces stay.
    expect(apply(formatters, 'abc ١٢ سبحان').text, '  سب');
  });

  test('digits keeps English digits only and respects the cap', () {
    final formatters = AppInputFormatters.digits(maxLength: 2);

    expect(apply(formatters, '12a٤5').text, '12');
  });

  test('without a cap the whole accepted text is kept', () {
    expect(apply(AppInputFormatters.digits(), '123456').text, '123456');
  });
}
