import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';

void main() {
  test('starts in QuranReady when already initialized', () async {
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () async {},
    );
    await useCase();

    final cubit = QuranCubit(initializeQuran: useCase);
    addTearDown(cubit.close);

    expect(cubit.state, isA<QuranReady>());
  });

  test('initialize emits QuranLoading then QuranReady on success', () async {
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () async {},
    );
    final cubit = QuranCubit(initializeQuran: useCase);
    addTearDown(cubit.close);

    final states = <QuranState>[];
    final sub = cubit.stream.listen(states.add);
    addTearDown(sub.cancel);

    await cubit.initialize();
    await pumpEventQueue();

    expect(states, hasLength(2));
    expect(states[0], isA<QuranLoading>());
    expect(states[1], isA<QuranReady>());
  });

  test('initialize ignores concurrent calls while loading', () async {
    final completer = Completer<void>();
    var calls = 0;
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () {
        calls++;
        return completer.future;
      },
    );
    final cubit = QuranCubit(initializeQuran: useCase);
    addTearDown(cubit.close);

    final first = cubit.initialize();
    final second = cubit.initialize();
    completer.complete();
    await Future.wait([first, second]);

    expect(calls, 1);
    expect(cubit.state, isA<QuranReady>());
  });

  test(
    'initialize emits QuranFailed and retry recovers to QuranReady',
    () async {
      var shouldFail = true;
      final useCase = InitializeQuranUseCase(
        logger: AppLogger(),
        init: () async {
          if (shouldFail) throw Exception('boom');
        },
      );
      final cubit = QuranCubit(initializeQuran: useCase);
      addTearDown(cubit.close);

      await cubit.initialize();
      expect(cubit.state, isA<QuranFailed>());
      expect((cubit.state as QuranFailed).failure, isA<QuranInitFailure>());

      shouldFail = false;
      await cubit.retry();
      expect(cubit.state, isA<QuranReady>());
    },
  );

  test('does not emit after cubit is closed during initialization', () async {
    final completer = Completer<void>();
    final useCase = InitializeQuranUseCase(
      logger: AppLogger(),
      init: () => completer.future,
    );
    final cubit = QuranCubit(initializeQuran: useCase);

    final future = cubit.initialize();
    await cubit.close();
    completer.complete();

    await future;
    expect(cubit.isClosed, isTrue);
  });
}
