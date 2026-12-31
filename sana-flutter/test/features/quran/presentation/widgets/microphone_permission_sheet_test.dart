import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/quran/presentation/widgets/reader/microphone_permission_sheet.dart';

class _FakeMicrophonePermissionService implements MicrophonePermissionService {
  _FakeMicrophonePermissionService({
    this.checkResult = const Success(MicrophonePermissionStatus.denied),
    this.requestResult = const Success(MicrophonePermissionStatus.granted),
  });

  Result<MicrophonePermissionStatus> checkResult;
  Result<MicrophonePermissionStatus> requestResult;

  int checkCalls = 0;
  int requestCalls = 0;

  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async {
    checkCalls++;
    return checkResult;
  }

  @override
  Future<Result<MicrophonePermissionStatus>> requestPermission() async {
    requestCalls++;
    return requestResult;
  }
}

class _FakeAppSettingsService implements AppSettingsService {
  Result<void> openAppSettingsResult = const Success(null);
  Result<void> openLocationSettingsResult = const Success(null);
  int openAppSettingsCalls = 0;

  @override
  Future<Result<void>> openAppSettings() async {
    openAppSettingsCalls++;
    return openAppSettingsResult;
  }

  @override
  Future<Result<void>> openLocationSettings() async =>
      openLocationSettingsResult;

  @override
  Future<Result<void>> openNotificationSettings() async => const Success(null);
}

Future<void> _openSheet(
  WidgetTester tester, {
  required Brightness brightness,
  required MicrophonePermissionService service,
  required AppSettingsService appSettingsService,
  required MicrophonePermissionStatus initialStatus,
  required VoidCallback onGranted,
}) async {
  await tester.pumpWidget(
    ToastificationWrapper(
      child: MaterialApp(
        theme: brightness == Brightness.dark
            ? AppTheme.dark()
            : AppTheme.light(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => AppBottomSheet.show<void>(
                  context,
                  title: 'tasmee',
                  body: MicrophonePermissionSheet(
                    microphonePermissionService: service,
                    appSettingsService: appSettingsService,
                    initialStatus: initialStatus,
                    onGranted: onGranted,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('MicrophonePermissionSheet', () {
    testWidgets(
      'requestPermission granted closes sheet and triggers callback',
      (tester) async {
        final service = _FakeMicrophonePermissionService(
          requestResult: const Success(MicrophonePermissionStatus.granted),
        );
        final appSettings = _FakeAppSettingsService();
        var granted = 0;

        await _openSheet(
          tester,
          brightness: Brightness.light,
          service: service,
          appSettingsService: appSettings,
          initialStatus: MicrophonePermissionStatus.denied,
          onGranted: () => granted++,
        );

        final l10n = AppLocalizations.of(
          tester.element(find.byType(MicrophonePermissionSheet)),
        );

        await tester.tap(find.text(l10n.microphoneAllow));
        await tester.pumpAndSettle();

        expect(service.requestCalls, 1);
        expect(granted, 1);
        expect(find.byType(MicrophonePermissionSheet), findsNothing);
      },
    );

    testWidgets('denied/permanentlyDenied shows settings flow and recovers', (
      tester,
    ) async {
      final service = _FakeMicrophonePermissionService(
        requestResult: const Success(MicrophonePermissionStatus.denied),
        checkResult: const Success(MicrophonePermissionStatus.granted),
      );
      final appSettings = _FakeAppSettingsService();
      var granted = 0;

      await _openSheet(
        tester,
        brightness: Brightness.light,
        service: service,
        appSettingsService: appSettings,
        initialStatus: MicrophonePermissionStatus.denied,
        onGranted: () => granted++,
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(MicrophonePermissionSheet)),
      );

      await tester.tap(find.text(l10n.microphoneAllow));
      await tester.pump();
      expect(find.text(l10n.microphonePermissionTitle), findsOneWidget);
      expect(find.text(l10n.microphoneDeniedTitle), findsNothing);

      service.requestResult = const Success(
        MicrophonePermissionStatus.permanentlyDenied,
      );
      await tester.tap(find.text(l10n.microphoneAllow));
      await tester.pump();
      expect(find.text(l10n.microphoneDeniedTitle), findsOneWidget);
      expect(find.text(l10n.openSettings), findsOneWidget);
    });
  });

  testWidgets('openAppSettings failure shows error toast', (tester) async {
    final service = _FakeMicrophonePermissionService();
    final appSettings = _FakeAppSettingsService()
      ..openAppSettingsResult = const FailureResult(UnknownFailure());

    await _openSheet(
      tester,
      brightness: Brightness.light,
      service: service,
      appSettingsService: appSettings,
      initialStatus: MicrophonePermissionStatus.permanentlyDenied,
      onGranted: () {},
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(MicrophonePermissionSheet)),
    );
    await tester.ensureVisible(find.text(l10n.openSettings));
    await tester.tap(find.text(l10n.openSettings));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(appSettings.openAppSettingsCalls, 1);
    expect(find.text(l10n.errorUnknown), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'resuming after openAppSettings rechecks and closes when granted',
    (tester) async {
      final service = _FakeMicrophonePermissionService(
        checkResult: const Success(MicrophonePermissionStatus.granted),
      );
      final appSettings = _FakeAppSettingsService();
      var granted = 0;

      await _openSheet(
        tester,
        brightness: Brightness.light,
        service: service,
        appSettingsService: appSettings,
        initialStatus: MicrophonePermissionStatus.permanentlyDenied,
        onGranted: () => granted++,
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(MicrophonePermissionSheet)),
      );
      await tester.ensureVisible(find.text(l10n.openSettings));
      await tester.tap(find.text(l10n.openSettings));
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(service.checkCalls, 1);
      expect(granted, 1);
      expect(find.byType(MicrophonePermissionSheet), findsNothing);
    },
  );
}
