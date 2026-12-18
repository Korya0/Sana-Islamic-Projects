import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';

/// Shared reading settings for surfaces without a reader (the home options
/// sheet), persisted through [AdhkarSettingsRepository].
class ReadingSettingsCubit extends Cubit<ReadingSettingsState> {
  ReadingSettingsCubit(this._repository)
    : super(const ReadingSettingsInitial());

  final AdhkarSettingsRepository _repository;

  Future<void> load() async {
    final settings = await _repository.readSettings();
    if (isClosed) return;
    emit(ReadingSettingsLoaded(settings));
  }

  /// Persists [settings] and applies them on success; the [Result] goes
  /// back to the view for its error feedback.
  Future<Result<void>> update(ReadingSettings settings) async {
    final result = await _repository.writeSettings(settings);
    if (isClosed) return result;
    if (result is Success<void>) emit(ReadingSettingsLoaded(settings));
    return result;
  }
}
