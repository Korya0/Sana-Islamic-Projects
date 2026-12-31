import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/features/adhkar/domain/constants/count_cooldown_limits.dart';

/// Gates counter increments by a minimum gap between accepted counts
/// (spec Part 5): always the simple shared minimum, longer per Arabic letter
/// when the adaptive setting is on. Decrements and resets are not gated.
class CountCooldown {
  DateTime? _lastCountAt;

  /// The gap required before counting [text] again.
  Duration cooldownFor(String text, {required bool adaptive}) {
    if (!adaptive) {
      return const Duration(milliseconds: CountCooldownLimits.minMs);
    }
    final ms = ArabicText.letterCount(text) * CountCooldownLimits.perLetterMs;
    return Duration(
      milliseconds: ms.clamp(
        CountCooldownLimits.minMs,
        CountCooldownLimits.maxMs,
      ),
    );
  }

  /// Whether a count of [text] is accepted at [now].
  bool canCount(String text, {required bool adaptive, required DateTime now}) {
    final last = _lastCountAt;
    return last == null ||
        now.difference(last) >= cooldownFor(text, adaptive: adaptive);
  }

  /// Records an accepted count at [now].
  void markCounted(DateTime now) => _lastCountAt = now;
}
