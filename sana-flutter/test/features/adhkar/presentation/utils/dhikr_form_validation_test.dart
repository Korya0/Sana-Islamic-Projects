import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_number_formatter.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/presentation/utils/dhikr_form_validation.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  late BuildContext captured;

  Future<BuildContext> pumpContext(WidgetTester tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    );
    return captured;
  }

  testWidgets('isValidDhikrForm requires valid text and target', (
    tester,
  ) async {
    await pumpContext(tester);

    expect(isValidDhikrForm(text: 'سبحان الله', targetText: ''), isTrue);
    expect(isValidDhikrForm(text: 'سبحان الله', targetText: '33'), isTrue);
    expect(
      isValidDhikrForm(text: 'اب', targetText: ''),
      isFalse,
      reason: 'two Arabic letters are too short',
    );
    expect(
      isValidDhikrForm(
        text: 'سبحان الله',
        targetText: '',
        existingTexts: ['سبحان الله'],
      ),
      isFalse,
      reason: 'duplicates an existing text',
    );
    expect(
      isValidDhikrForm(text: 'سبحان الله', targetText: '0'),
      isFalse,
      reason: 'zero is not a valid target',
    );
  });

  testWidgets('dhikrTextError reports too-short and duplicate only', (
    tester,
  ) async {
    final context = await pumpContext(tester);

    expect(dhikrTextError(context, '', const []), isNull);
    expect(dhikrTextError(context, 'اب', const []), context.l10n.textTooShort);
    expect(
      dhikrTextError(context, 'سبحان الله', ['سبحان الله']),
      context.l10n.textDuplicate,
    );
    expect(dhikrTextError(context, 'سبحان الله', const []), isNull);
  });

  testWidgets('dhikrTargetError reports an invalid target only', (
    tester,
  ) async {
    final context = await pumpContext(tester);

    expect(dhikrTargetError(context, ''), isNull);
    expect(dhikrTargetError(context, '33'), isNull);
    expect(
      dhikrTargetError(context, '0'),
      context.l10n.targetInvalid(
        AppNumberFormatter.grouped(AdhkarLimits.countCap),
      ),
    );
  });
}
