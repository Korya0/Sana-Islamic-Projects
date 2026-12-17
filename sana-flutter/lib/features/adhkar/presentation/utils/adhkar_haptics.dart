import 'dart:async';

import 'package:flutter/services.dart'
    show HapticFeedback, MissingPluginException;

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

/// Kind of haptic feedback the adhkar counters request: a strong pulse per
/// count and a double strong pulse when an item completes (the old app's
/// proven pattern).
enum AdhkarHapticKind { count, completion }

/// Performs haptic feedback. Injectable so cubit tests fake it instead of
/// going through platform channels; defaults to [HapticFeedback].
typedef AdhkarHapticFeedback = Future<void> Function(AdhkarHapticKind kind);

/// Plays one haptic for [kind] when the setting allows it, tolerating
/// platforms without haptics (e.g. desktop/web debug runs).
Future<void> playAdhkarHaptics(
  ReadingSettings settings,
  AdhkarHapticKind kind, {
  AdhkarHapticFeedback? feedback,
}) async {
  if (!settings.hapticsEnabled) return;
  try {
    await (feedback ?? _systemHaptics)(kind);
  } on MissingPluginException {
    return;
  }
}

Future<void> _systemHaptics(AdhkarHapticKind kind) async {
  switch (kind) {
    case AdhkarHapticKind.count:
      await HapticFeedback.vibrate();
    case AdhkarHapticKind.completion:
      await HapticFeedback.vibrate();
      await Future<void>.delayed(AppDurations.ms200);
      await HapticFeedback.vibrate();
  }
}
