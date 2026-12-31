import 'package:sana/core/l10n/generated/app_localizations.dart';

/// Display unit of a compact number (spec Part 1: compact display).
enum CompactNumberUnit { none, thousand, million, billion }

/// Arabic-Indic digits and display unit produced by [AppNumberFormatter].
class CompactNumber {
  const CompactNumber({required this.digits, required this.unit});

  /// Arabic-Indic digits, with one optional decimal separator («٫»).
  final String digits;

  /// The unit word that follows [digits], or [CompactNumberUnit.none].
  final CompactNumberUnit unit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompactNumber && other.digits == digits && other.unit == unit;

  @override
  int get hashCode => Object.hash(digits, unit);

  @override
  String toString() => 'CompactNumber(digits: $digits, unit: $unit)';
}

/// Formats counts for display (spec Part 1): full Arabic-Indic digits below
/// 1,000, then a compact value with at most one decimal and the unit word
/// resolved from l10n. Rounding is half-up in the current unit; a value that
/// rounds up to the next unit boundary is shown in that next unit.
abstract final class AppNumberFormatter {
  static const String decimalSeparator = '٫';

  static const int _thousand = 1000;
  static const int _million = 1000000;
  static const int _billion = 1000000000;

  static const String _asciiDigits = '0123456789';
  static const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Replaces ASCII digits in [value] with their Arabic-Indic glyphs.
  static String arabicDigits(String value) {
    final buffer = StringBuffer();
    for (final char in value.split('')) {
      final index = _asciiDigits.indexOf(char);
      buffer.write(index < 0 ? char : _arabicDigits[index]);
    }
    return buffer.toString();
  }

  /// The full value as un-abbreviated Arabic-Indic digits (0 and up).
  static String full(int value) => arabicDigits('${value < 0 ? 0 : value}');

  /// ASCII digits grouped with thousands separators for numeric inputs.
  static String grouped(int value) {
    final digits = '${value < 0 ? 0 : value}';
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Compact display parts; values below 0 are treated as 0.
  static CompactNumber compact(int value) {
    final number = value < 0 ? 0 : value;
    if (number < _thousand) {
      return CompactNumber(
        digits: arabicDigits('$number'),
        unit: CompactNumberUnit.none,
      );
    }
    if (number < _million) {
      final tenths = _tenths(number, _thousand);
      if (tenths < 10000) {
        return _scaled(tenths, CompactNumberUnit.thousand);
      }
      return _scaled(_tenths(number, _million), CompactNumberUnit.million);
    }
    if (number < _billion) {
      final tenths = _tenths(number, _million);
      if (tenths < 10000) {
        return _scaled(tenths, CompactNumberUnit.million);
      }
      return _scaled(_tenths(number, _billion), CompactNumberUnit.billion);
    }
    final tenths = _tenths(number, _billion);
    if (tenths < 10000) {
      return _scaled(tenths, CompactNumberUnit.billion);
    }
    // Beyond the supported count cap: keep a plain full value rather than
    // inventing another unit.
    return CompactNumber(
      digits: arabicDigits('$number'),
      unit: CompactNumberUnit.none,
    );
  }

  /// Localized compact display string (e.g. `١٢٫٣ ألف`), or the plain
  /// Arabic-Indic digits when the value is below 1,000.
  static String compactLocalized(AppLocalizations l10n, int value) {
    final compactNumber = compact(value);
    final unit = switch (compactNumber.unit) {
      CompactNumberUnit.none => '',
      CompactNumberUnit.thousand => l10n.appNumberThousand,
      CompactNumberUnit.million => l10n.appNumberMillion,
      CompactNumberUnit.billion => l10n.appNumberBillion,
    };
    if (unit.isEmpty) return compactNumber.digits;
    return '${compactNumber.digits} $unit';
  }

  /// Rounded half-up value in tenths of [unit] using integer arithmetic only.
  static int _tenths(int value, int unit) =>
      (value + (unit ~/ 20)) ~/ (unit ~/ 10);

  static CompactNumber _scaled(int tenths, CompactNumberUnit unit) {
    final whole = tenths ~/ 10;
    final fraction = tenths % 10;
    final digits = fraction == 0
        ? '$whole'
        : '$whole$decimalSeparator$fraction';
    return CompactNumber(digits: arabicDigits(digits), unit: unit);
  }
}
