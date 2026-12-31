import 'package:sana/core/l10n/generated/app_localizations.dart';

abstract final class FailureCodes {
  static const unknown = 'unknown';
  static const network = 'network';
  static const validation = 'validation';
  static const locationPermission = 'location_permission';
  static const locationUnavailable = 'location_unavailable';
  static const microphonePermission = 'microphone_permission';
  static const microphoneSettings = 'microphone_settings';
  static const quranInit = 'quran_init';
  static const quranShare = 'quran_share';
  static const share = 'share';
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

final class MicrophonePermissionFailure extends Failure {
  const MicrophonePermissionFailure();

  @override
  String get code => FailureCodes.microphonePermission;

  @override
  String message(AppLocalizations l10n) => l10n.microphonePermissionError;
}

final class MicrophoneSettingsFailure extends Failure {
  const MicrophoneSettingsFailure();

  @override
  String get code => FailureCodes.microphoneSettings;

  @override
  String message(AppLocalizations l10n) => l10n.microphoneSettingsError;
}

final class QuranInitFailure extends Failure {
  const QuranInitFailure();

  @override
  String get code => FailureCodes.quranInit;

  @override
  String message(AppLocalizations l10n) => l10n.quranInitError;
}

final class QuranShareFailure extends Failure {
  const QuranShareFailure();

  @override
  String get code => FailureCodes.quranShare;

  @override
  String message(AppLocalizations l10n) => l10n.quranShareExportError;
}

/// Generic image-share failure (used by the shared core share pipeline).
final class ShareFailure extends Failure {
  const ShareFailure();

  @override
  String get code => FailureCodes.share;

  @override
  String message(AppLocalizations l10n) => l10n.imageShareExportError;
}
