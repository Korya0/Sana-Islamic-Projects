import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

sealed class ReadingSettingsState {
  const ReadingSettingsState();
}

final class ReadingSettingsInitial extends ReadingSettingsState {
  const ReadingSettingsInitial();
}

final class ReadingSettingsLoaded extends ReadingSettingsState {
  const ReadingSettingsLoaded(this.settings);

  final ReadingSettings settings;
}
