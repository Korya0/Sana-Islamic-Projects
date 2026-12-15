import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';

Future<void> main() async {
  await runZonedGuarded(() async {
    await AppInitializer.initialize();
    runApp(const App());
  }, AppInitializer.handleZoneError);
}
