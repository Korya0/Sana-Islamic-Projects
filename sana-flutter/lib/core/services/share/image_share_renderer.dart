import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

/// Captures a [RepaintBoundary] identified by [boundaryKey] into PNG bytes.
final class ImageShareRenderer {
  ImageShareRenderer({AppLogger? logger}) : _logger = logger ?? AppLogger();

  final AppLogger _logger;

  Future<Result<Uint8List>> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = ImageShareConstants.defaultPixelRatio,
  }) async {
    try {
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        return const FailureResult(ShareFailure());
      }
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          return const FailureResult(ShareFailure());
        }
        return Success(byteData.buffer.asUint8List());
      } finally {
        image.dispose();
      }
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ImageShareRenderer: capturePng failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(ShareFailure());
    }
  }
}
