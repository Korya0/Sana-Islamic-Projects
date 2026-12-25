import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/quran/presentation/widgets/reader/microphone_permission_sheet.dart';

class _FakeMicrophonePermissionService implements MicrophonePermissionService {
  _FakeMicrophonePermissionService({
    this.checkResult = const Success(MicrophonePermissionStatus.denied),
    this.requestResult = const Success(MicrophonePermissionStatus.granted),
    this.settingsResult = const Success<void>(null),
  });

  Result<MicrophonePermissionStatus> checkResult;
  Result<MicrophonePermissionStatus> requestResult;
  Result<void> settingsResult;

  int checkCalls = 0;
  int requestCalls = 0;
  int settingsCalls = 0;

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

  @override
  Future<Result<void>> openAppSettings() async {
    settingsCalls++;
    return settingsResult;
  }
}

Future<void> _openSheet(
  WidgetTester tester, {
  required Brightness brightness,
  required MicrophonePermissionService service,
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
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: AppLocalizations.of(context).quranTasmee,
                body: MicrophonePermissionSheet(
                  microphonePermissionService: service,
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
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'rationale sheet grants permission, closes, and calls onGranted (${brightness.name})',
      (tester) async {
        final service = _FakeMicrophonePermissionService(
          requestResult: const Success(MicrophonePermissionStatus.granted),
        );
        var granted = 0;

        await _openSheet(
          tester,
          brightness: brightness,
          service: service,
          initialStatus: MicrophonePermissionStatus.denied,
          onGranted: () => granted++,
        );

        final l10n = AppLocalizations.of(
          tester.element(find.byType(MicrophonePermissionSheet)),
        );
        expect(find.text(l10n.microphonePermissionTitle), findsOneWidget);

        await tester.tap(find.text(l10n.microphoneAllow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(service.requestCalls, 1);
        expect(granted, 1);
        expect(find.byType(MicrophonePermissionSheet), findsNothing);
      },
    );

    testWidgets(
      'single denied keeps rationale state; permanentlyDenied shows settings (${brightness.name})',
      (tester) async {
        final service = _FakeMicrophonePermissionService(
          requestResult: const Success(MicrophonePermissionStatus.denied),
        );

        await _openSheet(
          tester,
          brightness: brightness,
          service: service,
          initialStatus: MicrophonePermissionStatus.denied,
          onGranted: () {},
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
      },
    );
  }

  testWidgets('openAppSettings failure shows error toast', (tester) async {
    final service = _FakeMicrophonePermissionService(
      settingsResult: const FailureResult(MicrophoneSettingsFailure()),
    );

    await _openSheet(
      tester,
      brightness: Brightness.light,
      service: service,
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

    expect(service.settingsCalls, 1);
    expect(find.text(l10n.microphoneSettingsError), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'resuming after openAppSettings rechecks and closes when granted',
    (tester) async {
      final service = _FakeMicrophonePermissionService(
        checkResult: const Success(MicrophonePermissionStatus.granted),
        settingsResult: const Success<void>(null),
      );
      var granted = 0;

      await _openSheet(
        tester,
        brightness: Brightness.light,
        service: service,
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
