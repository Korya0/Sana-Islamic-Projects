import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/share/image_share_renderer.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';

/// Captures a [RepaintBoundary] identified by [boundaryKey] into PNG bytes.
final class AyahShareRenderer {
  AyahShareRenderer({required AppLogger logger})
    : _delegate = ImageShareRenderer(logger: logger);

  final ImageShareRenderer _delegate;

  Future<Result<Uint8List>> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = QuranShareKeys.defaultPixelRatio,
  }) async {
    final result = await _delegate.capturePng(
      boundaryKey,
      pixelRatio: pixelRatio,
    );
    return switch (result) {
      Success() => result,
      FailureResult() => const FailureResult(QuranShareFailure()),
    };
  }
}
