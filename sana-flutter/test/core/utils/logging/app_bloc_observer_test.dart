import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/logging/app_bloc_observer.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

sealed class _State {
  const _State();
}

final class _Idle extends _State {
  const _Idle();

  @override
  String toString() => '_Idle';
}

final class _Tick extends _State {
  const _Tick(this.value);

  final int value;

  @override
  String toString() => '_Tick($value)';
}

class _TestCubit extends Cubit<_State> {
  _TestCubit() : super(const _Idle());
}

void main() {
  late List<String> captured;
  late void Function(String?, {int? wrapWidth}) originalDebugPrint;
  late AppBlocObserver observer;
  late _TestCubit cubit;

  setUp(() {
    captured = [];
    originalDebugPrint = debugPrint;
    debugPrint = (String? line, {int? wrapWidth}) {
      if (line != null) captured.add(line);
    };
    observer = AppBlocObserver(AppLogger(style: AppLoggerStyle.plain));
    cubit = _TestCubit();
  });

  tearDown(() async {
    debugPrint = originalDebugPrint;
    captured.clear();
    await cubit.close();
  });

  test('logs a state transition but not repeated same-type updates', () {
    observer.onChange(
      cubit,
      Change(currentState: const _Idle(), nextState: const _Tick(1)),
    );
    observer.onChange(
      cubit,
      Change(currentState: const _Tick(1), nextState: const _Tick(2)),
    );
    observer.onChange(
      cubit,
      Change(currentState: const _Tick(2), nextState: const _Tick(3)),
    );
    observer.onChange(
      cubit,
      Change(currentState: const _Tick(3), nextState: const _Idle()),
    );

    expect(
      captured.any((line) => line.contains('_Idle -> _Tick')),
      isTrue,
    );
    expect(
      captured.any((line) => line.contains('_Tick(3) -> _Idle')),
      isTrue,
    );
  });

  test('still logs bloc errors', () {
    observer.onError(cubit, Exception('boom'), StackTrace.empty);

    expect(captured.any((line) => line.contains('boom')), isTrue);
  });
}
