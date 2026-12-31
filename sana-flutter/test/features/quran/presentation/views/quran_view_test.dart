import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';

class _FakeMicrophonePermissionService implements MicrophonePermissionService {
  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async =>
      const Success(MicrophonePermissionStatus.granted);

  @override
  Future<Result<MicrophonePermissionStatus>> requestPermission() async =>
      const Success(MicrophonePermissionStatus.granted);
}

class _FakeAppSettingsService implements AppSettingsService {
  @override
  Future<Result<void>> openAppSettings() async => const Success<void>(null);

  @override
  Future<Result<void>> openLocationSettings() async =>
      const Success<void>(null);

  @override
  Future<Result<void>> openNotificationSettings() async =>
      const Success<void>(null);
}

class _FakeInitializeQuranUseCase extends InitializeQuranUseCase {
  _FakeInitializeQuranUseCase(this._handler)
    : super(logger: AppLogger(), init: () async {});

  final Future<Result<void>> Function() _handler;

  @override
  Future<Result<void>> call() => _handler();
}

Widget _buildApp({required Brightness brightness}) {
  return MaterialApp(
    theme: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
    locale: const Locale('ar'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<QuranCubit>(
      create: (_) {
        final cubit = getIt<QuranCubit>();
        unawaited(cubit.initialize());
        return cubit;
      },
      child: QuranView(
        microphonePermissionService: _FakeMicrophonePermissionService(),
        appSettingsService: _FakeAppSettingsService(),
      ),
    ),
  );
}

void main() {
  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('QuranView renders progress indicator while loading', (
    tester,
  ) async {
    final completer = Completer<Result<void>>();
    getIt
      ..registerLazySingleton<MicrophonePermissionService>(
        _FakeMicrophonePermissionService.new,
      )
      ..registerFactory<QuranCubit>(
        () => QuranCubit(
          initializeQuran: _FakeInitializeQuranUseCase(() => completer.future),
        ),
      );

    await tester.pumpWidget(_buildApp(brightness: Brightness.light));
    await tester.pump();

    expect(find.byType(AppCircleProgress), findsOneWidget);
    expect(find.byType(AppStateContent), findsNothing);

    // Replace the widget tree before completing so the cubit closes and does
    // not mount QuranLibraryScreen without QuranLibrary.init().
    await tester.pumpWidget(const SizedBox.shrink());
    completer.complete(const Success(null));
    await tester.pump();
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'QuranView shows localized error state and retries (${brightness.name})',
      (tester) async {
        var calls = 0;
        final pendingRetry = Completer<Result<void>>();
        getIt
          ..registerLazySingleton<MicrophonePermissionService>(
            _FakeMicrophonePermissionService.new,
          )
          ..registerFactory<QuranCubit>(
            () => QuranCubit(
              initializeQuran: _FakeInitializeQuranUseCase(() {
                calls++;
                if (calls == 1) {
                  return Future.value(const FailureResult(QuranInitFailure()));
                }
                return pendingRetry.future;
              }),
            ),
          );

        await tester.pumpWidget(_buildApp(brightness: brightness));
        await tester.pump();
        await tester.pump();

        final context = tester.element(find.byType(QuranView));
        final l10n = AppLocalizations.of(context);

        expect(find.byType(AppStateContent), findsOneWidget);
        expect(find.text(l10n.quranInitError), findsOneWidget);
        expect(calls, 1);

        await tester.tap(find.text(l10n.stateRetry));
        await tester.pump();

        expect(calls, 2);
        pendingRetry.complete(const FailureResult(QuranInitFailure()));
        await tester.pump();
      },
    );
  }
}
