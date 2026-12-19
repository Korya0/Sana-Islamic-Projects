import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/formatters/app_number_formatter.dart';

void main() {
  group('AppNumberFormatter.compact', () {
    test('keeps values below 1,000 as full Arabic digits', () {
      expect(
        AppNumberFormatter.compact(0),
        const CompactNumber(digits: '٠', unit: CompactNumberUnit.none),
      );
      expect(
        AppNumberFormatter.compact(7),
        const CompactNumber(digits: '٧', unit: CompactNumberUnit.none),
      );
      expect(
        AppNumberFormatter.compact(999),
        const CompactNumber(digits: '٩٩٩', unit: CompactNumberUnit.none),
      );
    });

    test('shows thousands with at most one decimal and no trailing zero', () {
      expect(
        AppNumberFormatter.compact(1000),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.thousand),
      );
      expect(
        AppNumberFormatter.compact(12345),
        const CompactNumber(digits: '١٢٫٣', unit: CompactNumberUnit.thousand),
      );
      expect(
        AppNumberFormatter.compact(22000),
        const CompactNumber(digits: '٢٢', unit: CompactNumberUnit.thousand),
      );
      expect(
        AppNumberFormatter.compact(12400),
        const CompactNumber(digits: '١٢٫٤', unit: CompactNumberUnit.thousand),
      );
      expect(
        AppNumberFormatter.compact(999949),
        const CompactNumber(digits: '٩٩٩٫٩', unit: CompactNumberUnit.thousand),
      );
    });

    test('rounds half-up, including on the decimal and unit boundary', () {
      // 1.05 thousand rounds half-up to 1.1, not down to 1.0.
      expect(
        AppNumberFormatter.compact(1050),
        const CompactNumber(digits: '١٫١', unit: CompactNumberUnit.thousand),
      );
      // 12.35 thousand rounds half-up to 12.4.
      expect(
        AppNumberFormatter.compact(12350),
        const CompactNumber(digits: '١٢٫٤', unit: CompactNumberUnit.thousand),
      );
      // 999.95 thousand rounds up to the next unit (one million).
      expect(
        AppNumberFormatter.compact(999950),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.million),
      );
      expect(
        AppNumberFormatter.compact(999999),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.million),
      );
    });

    test('shows millions with at most one decimal and no trailing zero', () {
      expect(
        AppNumberFormatter.compact(1000000),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.million),
      );
      expect(
        AppNumberFormatter.compact(1200000),
        const CompactNumber(digits: '١٫٢', unit: CompactNumberUnit.million),
      );
      expect(
        AppNumberFormatter.compact(1250000),
        const CompactNumber(digits: '١٫٣', unit: CompactNumberUnit.million),
      );
      expect(
        AppNumberFormatter.compact(999949999),
        const CompactNumber(digits: '٩٩٩٫٩', unit: CompactNumberUnit.million),
      );
    });

    test('rounds the top of the millions range up to one billion', () {
      expect(
        AppNumberFormatter.compact(999950000),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.billion),
      );
      expect(
        AppNumberFormatter.compact(999999999),
        const CompactNumber(digits: '١', unit: CompactNumberUnit.billion),
      );
    });
  });

  group('AppNumberFormatter.arabicDigits', () {
    test('converts ASCII digits to Arabic-Indic digits', () {
      expect(AppNumberFormatter.arabicDigits('0123456789'), '٠١٢٣٤٥٦٧٨٩');
    });

    test('leaves Arabic text and decimal separators alone', () {
      expect(AppNumberFormatter.arabicDigits('باقي 12 من 33'), 'باقي ١٢ من ٣٣');
      expect(AppNumberFormatter.arabicDigits('١٢٫٣'), '١٢٫٣');
    });
  });

  group('AppNumberFormatter.grouped', () {
    test('groups ASCII digits in threes', () {
      expect(AppNumberFormatter.grouped(0), '0');
      expect(AppNumberFormatter.grouped(999), '999');
      expect(AppNumberFormatter.grouped(1000), '1,000');
      expect(AppNumberFormatter.grouped(999999999), '999,999,999');
    });
  });
}
