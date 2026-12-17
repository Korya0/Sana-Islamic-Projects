import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

void main() {
  group('TasbeehItem', () {
    test('counted increments and reports the remaining repetitions', () {
      const item = TasbeehItem(id: 1, text: 'سبحان الله', targetCount: 3);

      final once = item.counted();

      expect(once.count, 1);
      expect(once.remaining, 2);
      expect(once.isAtTarget, isFalse);
      expect(item.count, 0, reason: 'the entity itself is immutable');
    });

    test('at the target the next tap starts a new cycle at one', () {
      const item = TasbeehItem(
        id: 1,
        text: 'سبحان الله',
        targetCount: 2,
        count: 2,
      );

      expect(item.isAtTarget, isTrue);
      expect(item.counted().count, 1);
    });

    test('free counting stops at the cap', () {
      const item = TasbeehItem(
        id: 1,
        text: 'سبحان الله',
        count: AdhkarLimits.countCap,
      );

      expect(item.hasTarget, isFalse);
      expect(item.remaining, isNull);
      expect(item.counted().count, AdhkarLimits.countCap);
    });

    test('decrement floors at zero and reset clears the counter', () {
      const item = TasbeehItem(id: 1, text: 'سبحان الله', count: 2);

      expect(item.decremented().count, 1);
      expect(item.decremented().decremented().decremented().count, 0);
      expect(item.reset().count, 0);
    });

    test('copyWith keeps the target unless it is explicitly replaced', () {
      const item = TasbeehItem(id: 1, text: 'سبحان الله', targetCount: 33);

      expect(item.copyWith(count: 5).targetCount, 33);
      expect(item.copyWith(targetCount: () => null).targetCount, isNull);
      expect(item.copyWith(targetCount: () => 7).targetCount, 7);
    });

    test('equality covers text, target, and count', () {
      const a = TasbeehItem(
        id: 1,
        text: 'سبحان الله',
        targetCount: 3,
        count: 1,
      );
      const b = TasbeehItem(
        id: 1,
        text: 'سبحان الله',
        targetCount: 3,
        count: 1,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.copyWith(count: 2), isFalse);
    });
  });
}
