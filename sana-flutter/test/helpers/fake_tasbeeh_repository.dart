import 'dart:async';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';

/// In-memory fake for tasbeeh cubit and widget tests.
final class FakeTasbeehRepository implements TasbeehRepository {
  FakeTasbeehRepository({
    this._saved = const SavedTasbeeh(),
    this.writeFailure,
  });

  SavedTasbeeh _saved;
  Failure? writeFailure;
  int writeCalls = 0;

  /// When set, every write waits for this completer before settling.
  Completer<void>? writeGate;

  /// When true, the next write (after any gate) fails once.
  bool failNextWrite = false;

  /// 1-based write-call number to fail once (0 = never); checked after any
  /// gate, independently of [failNextWrite].
  int failOnWriteCall = 0;

  SavedTasbeeh get saved => _saved;

  @override
  Future<SavedTasbeeh> read() async => _saved;

  @override
  Future<Result<void>> write(SavedTasbeeh saved) async {
    writeCalls++;
    final gate = writeGate;
    if (gate != null) await gate.future;
    if (failNextWrite) {
      failNextWrite = false;
      return FailureResult(writeFailure ?? const UnknownFailure());
    }
    if (failOnWriteCall != 0 && failOnWriteCall == writeCalls) {
      return FailureResult(writeFailure ?? const UnknownFailure());
    }
    final failure = writeFailure;
    if (failure != null) return FailureResult(failure);
    _saved = saved;
    return const Success<void>(null);
  }
}
