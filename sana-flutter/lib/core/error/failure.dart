import 'package:sana/core/l10n/generated/app_localizations.dart';

abstract final class FailureCodes {
  static const unknown = 'unknown';
  static const network = 'network';
  static const validation = 'validation';
}

sealed class Failure {
  const Failure();

  String get code;

  String message(AppLocalizations l10n);
}

final class UnknownFailure extends Failure {
  const UnknownFailure();

  @override
  String get code => FailureCodes.unknown;

  @override
  String message(AppLocalizations l10n) => l10n.errorUnknown;
}

final class NetworkFailure extends Failure {
  const NetworkFailure();

  @override
  String get code => FailureCodes.network;

  @override
  String message(AppLocalizations l10n) => l10n.errorNetwork;
}

final class ValidationFailure extends Failure {
  const ValidationFailure();

  @override
  String get code => FailureCodes.validation;

  @override
  String message(AppLocalizations l10n) => l10n.errorValidation;
}
