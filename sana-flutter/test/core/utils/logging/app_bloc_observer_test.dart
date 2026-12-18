import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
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
  late MemoryOutput output;
  late AppBlocObserver observer;
  late _TestCubit cubit;

  setUp(() {
    output = MemoryOutput(bufferSize: 100);
    observer = AppBlocObserver(
      AppLogger(
        Logger(output: output, printer: SimplePrinter(printTime: false)),
      ),
    );
    cubit = _TestCubit();
  });

  tearDown(() async {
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

    expect(output.buffer.length, 2);
    expect(output.buffer.first.lines.join('\n'), contains('_Idle -> _Tick'));
    expect(output.buffer.last.lines.join('\n'), contains('_Tick(3) -> _Idle'));
  });

  test('still logs bloc errors', () {
    observer.onError(cubit, Exception('boom'), StackTrace.empty);

    expect(output.buffer.length, 1);
    expect(output.buffer.single.lines.join('\n'), contains('boom'));
  });
}
