import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';

void main() {
  test('call initializes once and marks isInitialized true', () async {
    var calls = 0;
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () async {
        calls++;
      },
    );

    final result = await useCase();

    expect(result, isA<Success<void>>());
    expect(useCase.isInitialized, isTrue);
    expect(calls, 1);
  });

  test('concurrent calls share a single in-flight initialization', () async {
    var calls = 0;
    final completer = Completer<void>();
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () {
        calls++;
        return completer.future;
      },
    );

    final first = useCase();
    final second = useCase();
    completer.complete();

    final results = await Future.wait([first, second]);

    expect(calls, 1);
    expect(results.every((r) => r is Success<void>), isTrue);
    expect(useCase.isInitialized, isTrue);
  });

  test('call returns QuranInitFailure and allows retry on error', () async {
    var calls = 0;
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () async {
        calls++;
        if (calls == 1) throw Exception('init failed');
      },
    );

    final first = await useCase();
    expect(first, isA<FailureResult<void>>());
    expect((first as FailureResult<void>).failure, isA<QuranInitFailure>());
    expect(useCase.isInitialized, isFalse);

    final retry = await useCase();
    expect(retry, isA<Success<void>>());
    expect(useCase.isInitialized, isTrue);
    expect(calls, 2);
  });
}
