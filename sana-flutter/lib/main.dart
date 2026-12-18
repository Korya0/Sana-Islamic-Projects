import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/features/adhkar_router.dart';

Future<void> main() async {
  await runZonedGuarded(() async {
    await AppInitializer.initialize();
    // Deliberately unawaited: notification taps route in the background.
    unawaited(listenToAdhkarNotificationTaps(appRouter));
    runApp(const App());
  }, AppInitializer.handleZoneError);
}
