import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
import 'package:sana/features/adhkar/domain/services/adhkar_audio_player.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';

/// The flow only asserts that the controls drive the player, so the real
/// player is replaced by a recording fake on the device run.
final class _FakeAudioPlayer implements AdhkarAudioPlayer {
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  final StreamController<int> _currentIndexController =
      StreamController<int>.broadcast();

  int pauseCalls = 0;
  int stopCalls = 0;
  final List<({List<String> paths, int startIndex})> playCalls = [];

  @override
  Future<void> playItems(List<String> assetPaths, {int startIndex = 0}) async {
    playCalls.add((paths: assetPaths, startIndex: startIndex));
    _currentIndexController.add(startIndex);
    _playingController.add(true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    _playingController.add(false);
  }

  @override
  Future<void> resume() async => _playingController.add(true);

  @override
  Future<void> stop() async {
    stopCalls++;
    _playingController.add(false);
  }

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<int> get currentIndexStream => _currentIndexController.stream;

  @override
  Stream<bool> get completedStream => Stream<bool>.empty();

  @override
  Future<void> dispose() async {
    await _playingController.close();
    await _currentIndexController.close();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late _FakeAudioPlayer audio;

  setUpAll(() async {
    await AppInitializer.initialize();
    audio = _FakeAudioPlayer();
    await getIt.unregister<AdhkarAudioPlayer>();
    getIt.registerLazySingleton<AdhkarAudioPlayer>(() => audio);
  });

  setUp(() {
    audio.playCalls.clear();
    audio.pauseCalls = 0;
    audio.stopCalls = 0;
  });

  Future<void> launchApp(WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> openCategory(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsOneWidget);
  }

  Future<void> returnHome(WidgetTester tester) async {
    if (find.byIcon(AppIcons.close).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
    }
    if (find.byType(AdhkarReaderView).evaluate().isNotEmpty) {
      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      if (find.text('خروج').evaluate().isNotEmpty) {
        await tester.tap(find.text('خروج'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.byType(AdhkarReaderView), findsNothing);
  }

  testWidgets('counting a category to completion closes the reader', (
    tester,
  ) async {
    await launchApp(tester);
    await openCategory(tester, AppIcons.sleep);

    var taps = 0;
    while (find.byType(AdhkarReaderView).evaluate().isNotEmpty && taps < 400) {
      await tester.tap(find.byKey(const ValueKey('adhkar_counter_tap')));
      await tester.pumpAndSettle();
      taps++;
    }

    expect(taps, lessThan(400), reason: 'the session never completed');
    expect(find.byType(AdhkarReaderView), findsNothing);
    expect(find.text('الأذكار'), findsOneWidget);
  });

  testWidgets('reading settings survive leaving and reopening', (tester) async {
    await launchApp(tester);
    await openCategory(tester, AppIcons.sleep);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    // In RTL the slider's maximum sits at the left end of the track.
    await tester.tapAt(
      tester.getRect(find.byType(Slider)).centerLeft + const Offset(12, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 4);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(AdhkarReaderView), findsNothing);

    // A fresh reader cubit reads the persisted settings back from storage.
    await openCategory(tester, AppIcons.sleep);
    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 4);

    // Restore the default step so a re-run starts clean.
    await tester.tapAt(tester.getRect(find.byType(Slider)).center);
    await tester.pumpAndSettle();

    await returnHome(tester);
  });

  testWidgets('audio playback starts, pauses, and stops', (tester) async {
    await launchApp(tester);
    await openCategory(tester, AppIcons.morning);

    await tester.tap(find.byKey(const ValueKey('adhkar_playback_chip')));
    await tester.pumpAndSettle();
    expect(audio.playCalls, hasLength(1));

    await tester.tap(find.byKey(const ValueKey('adhkar_playback_chip')));
    await tester.pumpAndSettle();
    expect(audio.pauseCalls, 1);

    await tester.tap(find.byKey(const ValueKey('adhkar_next')));
    await tester.pumpAndSettle();
    expect(audio.stopCalls, greaterThan(0));

    await returnHome(tester);
  });
}
