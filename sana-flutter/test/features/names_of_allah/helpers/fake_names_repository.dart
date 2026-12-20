import 'dart:async';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';

import 'sample_names.dart';

/// Configurable in-memory repository: returns [names], fails when
/// [shouldFail] is set, or stays pending while [completer] is set.
final class FakeNamesOfAllahRepository implements NamesOfAllahRepository {
  FakeNamesOfAllahRepository({
    this.names = sampleNames,
    this.completer,
    this.shouldFail = false,
  });

  List<NameOfAllahModel> names;
  Completer<Result<List<NameOfAllahModel>>>? completer;
  bool shouldFail;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() {
    final pending = completer;
    if (pending != null) return pending.future;
    if (shouldFail) {
      return Future.value(const FailureResult(UnknownFailure()));
    }
    return Future.value(Success(names));
  }
}
