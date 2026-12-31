import 'dart:async';

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';

Future<void> main() async {
  await runZonedGuarded(() async {
    await AppInitializer.initialize();
    // Deliberately unawaited: notification taps route in the background.
    unawaited(listenToAdhkarNotificationTaps(appRouter));
    runApp(
      // Debug preview
      kDebugMode && kIsWeb
          ? DevicePreview(builder: (context) => const App())
          // Release
          : const App(),
    );
  }, AppInitializer.handleZoneError);
}
