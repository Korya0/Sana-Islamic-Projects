import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/presentation/cubits/ayah_share/ayah_share_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/ayah_share/ayah_share_state.dart';
import 'package:sana/features/quran/services/ayah_share_export_service.dart';

class _FakeExportService implements AyahShareExportService {
  _FakeExportService();

  int callCount = 0;

  @override
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    callCount++;
    return const Success(null);
  }
}

void main() {
  const sampleItems = [
    AyahShareItem(
      surahNumber: 112,
      surahName: 'الإخلاص',
      ayahNumber: 1,
      ayahUQNumber: 6222,
      text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
    ),
  ];

  group('AyahShareCubit', () {
    test('toggles light and dark mode', () {
      final cubit = AyahShareCubit(
        items: sampleItems,
        initialIsDark: false,
        exportService: _FakeExportService(),
      );
      addTearDown(cubit.close);

      expect(cubit.state.isDark, isFalse);
      cubit.setDarkMode(true);
      expect(cubit.state.isDark, isTrue);
      expect(cubit.state, isA<AyahSharePreview>());
    });

    test('emits exporting then exported on successful share', () async {
      final fakeExport = _FakeExportService();
      final cubit = AyahShareCubit(
        items: sampleItems,
        initialIsDark: false,
        exportService: fakeExport,
      );
      addTearDown(cubit.close);

      final states = <AyahShareState>[];
      final sub = cubit.stream.listen(states.add);
      addTearDown(sub.cancel);

      await cubit.shareImage(
        capturePng: () async => Success(Uint8List.fromList([1, 2, 3])),
        fileName: 'sana_ayah_112_1.png',
      );
      await Future<void>.delayed(Duration.zero);

      expect(fakeExport.callCount, 1);
      expect(states.length, 2);
      expect(states[0], isA<AyahShareExporting>());
      expect(states[1], isA<AyahShareExported>());
    });

    test('emits failed when capture returns failure', () async {
      final fakeExport = _FakeExportService();
      final cubit = AyahShareCubit(
        items: sampleItems,
        initialIsDark: false,
        exportService: fakeExport,
      );
      addTearDown(cubit.close);

      await cubit.shareImage(
        capturePng: () async => const FailureResult(QuranShareFailure()),
        fileName: 'sana_ayah_112_1.png',
      );

      expect(fakeExport.callCount, 0);
      expect(cubit.state, isA<AyahShareFailed>());
    });
  });
}
