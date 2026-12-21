import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/count_cooldown_limits.dart';
import 'package:sana/features/adhkar/domain/services/count_cooldown.dart';

void main() {
  final start = DateTime(2026, 12, 20, 12);

  group('CountCooldown', () {
    test('with the adaptive setting off it keeps the shared minimum', () {
      expect(
        CountCooldown().cooldownFor('سبحان الله', adaptive: false),
        const Duration(milliseconds: CountCooldownLimits.minMs),
      );
    });

    test('the adaptive duration grows with the Arabic letters', () {
      final cooldown = CountCooldown().cooldownFor(
        'سبحان الله وبحمده سبحان الله العظيم',
        adaptive: true,
      );

      expect(cooldown.inMilliseconds, greaterThan(CountCooldownLimits.minMs));
      expect(cooldown.inMilliseconds, lessThan(CountCooldownLimits.maxMs));
    });

    test('short and very long texts clamp to the min and max', () {
      final cooldown = CountCooldown();

      expect(
        cooldown.cooldownFor('اب', adaptive: true).inMilliseconds,
        CountCooldownLimits.minMs,
      );
      expect(
        cooldown
            .cooldownFor('سبحان الله ' * 100, adaptive: true)
            .inMilliseconds,
        CountCooldownLimits.maxMs,
      );
    });

    test('the first count is allowed, then the gap must pass', () {
      final cooldown = CountCooldown();
      final gap = cooldown.cooldownFor('سبحان الله', adaptive: true);

      expect(
        cooldown.canCount('سبحان الله', adaptive: true, now: start),
        isTrue,
      );

      cooldown.markCounted(start);

      expect(
        cooldown.canCount(
          'سبحان الله',
          adaptive: true,
          now: start.add(gap - const Duration(milliseconds: 1)),
        ),
        isFalse,
      );
      expect(
        cooldown.canCount('سبحان الله', adaptive: true, now: start.add(gap)),
        isTrue,
      );
    });
  });
}
