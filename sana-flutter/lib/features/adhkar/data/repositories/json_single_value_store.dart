import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/utils/logging/app_logger.dart';

/// Reads and writes one JSON value under one storage [key] for the adhkar
/// single-value repositories: tolerant reads fall back to [fallback]
/// without touching the stored payload, writes report [Result] failures.
/// Wrappers differ only in key, mapping, and log labels.
final class JsonSingleValueStore<T> {
  JsonSingleValueStore({
    required this.storage,
    required this.key,
    required this.decode,
    required this.encode,
    required this.fallback,
    required this.readLogLabel,
    required this.writeLogLabel,
    this.logger,
  });

  final LocalStorage storage;
  final String key;
  final T Function(Map<String, dynamic> json) decode;
  final Map<String, Object?> Function(T value) encode;
  final T fallback;
  final String readLogLabel;
  final String writeLogLabel;
  final AppLogger? logger;

  Future<T> read() async {
    try {
      final raw = await storage.read(key);
      if (raw == null) return fallback;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return fallback;
      return decode(decoded.cast<String, dynamic>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      logger?.error(readLogLabel, error: error, stackTrace: stackTrace);
      return fallback;
    }
  }

  Future<Result<void>> write(T value) async {
    try {
      await storage.write(key, jsonEncode(encode(value)));
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      logger?.error(writeLogLabel, error: error, stackTrace: stackTrace);
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
