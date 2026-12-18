import 'package:sana/core/l10n/generated/app_localizations.dart';

abstract final class FailureCodes {
  static const unknown = 'unknown';
  static const network = 'network';
  static const validation = 'validation';
  static const locationPermission = 'location_permission';
  static const locationUnavailable = 'location_unavailable';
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

final class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure();

  @override
  String get code => FailureCodes.locationPermission;

  @override
  String message(AppLocalizations l10n) => l10n.locationPermissionDeniedTitle;
}

final class LocationFailure extends Failure {
  const LocationFailure();

  @override
  String get code => FailureCodes.locationUnavailable;

  @override
  String message(AppLocalizations l10n) => l10n.locationUnavailableTitle;
}
