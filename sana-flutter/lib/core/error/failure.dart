import 'package:sana/core/l10n/generated/app_localizations.dart';

sealed class Failure {
  const Failure(this.code);

  final String code;

  String message(AppLocalizations l10n) => switch (code) {
    'network' => l10n.errorNetwork,
    'validation' => l10n.errorValidation,
    _ => l10n.errorUnknown,
  };
}

final class UnknownFailure extends Failure {
  const UnknownFailure() : super('unknown');
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super('network');
}

final class ValidationFailure extends Failure {
  const ValidationFailure() : super('validation');
}
