import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

/// Contract for sharing generated PNG bytes without relying on `dart:io`.
abstract interface class ImageShareExportService {
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  });
}

/// Default implementation backed by `share_plus` using in-memory
/// [XFile.fromData] so both Android and local Web builds work safely.
final class SharePlusImageExportService implements ImageShareExportService {
  SharePlusImageExportService({AppLogger? logger})
    : _logger = logger ?? AppLogger();

  final AppLogger _logger;

  @override
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    try {
      final file = XFile.fromData(
        pngBytes,
        mimeType: ImageShareConstants.pngMimeType,
        name: fileName,
      );
      await SharePlus.instance.share(ShareParams(files: [file]));
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ImageShareExportService: sharePng failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(ShareFailure());
    }
  }
}
