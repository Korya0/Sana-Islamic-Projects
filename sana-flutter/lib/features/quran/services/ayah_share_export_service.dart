import 'dart:typed_data';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/share/image_share_export_service.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

/// Contract for sharing generated ayah PNG bytes without relying on `dart:io`.
abstract interface class AyahShareExportService {
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  });
}

/// Default implementation backed by `share_plus` using in-memory [XFile].
final class SharePlusAyahExportService implements AyahShareExportService {
  SharePlusAyahExportService({required AppLogger logger})
    : _delegate = SharePlusImageExportService(logger: logger);

  final SharePlusImageExportService _delegate;

  @override
  Future<Result<void>> sharePng({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    final result = await _delegate.sharePng(
      pngBytes: pngBytes,
      fileName: fileName,
    );
    return switch (result) {
      Success() => result,
      FailureResult() => const FailureResult(QuranShareFailure()),
    };
  }
}
