import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';

/// Contract for sharing generated ayah PNG bytes without relying on `dart:io`.
abstract interface class AyahShareExportService {
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  });
}

/// Default implementation backed by `share_plus` using in-memory
/// [XFile.fromData] so both Android and local Web builds work safely without
/// `dart:io`.
final class SharePlusAyahExportService implements AyahShareExportService {
  SharePlusAyahExportService({AppLogger? logger})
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
        mimeType: QuranShareKeys.pngMimeType,
        name: fileName,
      );
      await SharePlus.instance.share(ShareParams(files: [file]));
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AyahShareExportService: sharePng failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(QuranShareFailure());
    }
  }
}
