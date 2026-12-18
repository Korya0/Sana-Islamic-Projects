import 'package:flutter/services.dart' show rootBundle;
import 'package:get_it/get_it.dart';

import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/names_of_allah/data/data_sources/names_of_allah_local_data_source.dart';
import 'package:sana/features/names_of_allah/data/repositories/names_of_allah_repository.dart';

/// Names of Allah registrations, called from `initDependencies`.
void setupNamesOfAllahDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<NamesOfAllahLocalDataSource>(
      () => NamesOfAllahLocalDataSource(rootBundle),
    )
    ..registerLazySingleton<NamesOfAllahRepository>(
      () => NamesOfAllahRepositoryImpl(
        getIt<NamesOfAllahLocalDataSource>(),
        getIt<AppLogger>(),
      ),
    );
}
