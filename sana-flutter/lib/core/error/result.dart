import 'package:sana/core/error/failure.dart';

/// Outcome of a repository/service call: either a [Success] carrying the
/// value or a [FailureResult] carrying the [Failure]. Consume with a
/// `switch` over the sealed class; raw exceptions never cross layers.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
