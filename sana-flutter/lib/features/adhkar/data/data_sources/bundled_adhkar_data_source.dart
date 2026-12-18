import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/features/adhkar/data/models/azkar_category_model.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';

/// Reads the bundled adhkar JSON assets (spec Part 7: content ships with
/// the app and renders unchanged). Throws on missing/corrupt assets;
/// the repository catches and converts to a [Failure].
final class BundledAzkarDataSource {
  BundledAzkarDataSource({required this._bundle});

  final AssetBundle _bundle;

  Future<List<AzkarCategoryModel>> loadCategories() {
    return _loadList(AppAssets.azkarCategories, AzkarCategoryModel.fromJson);
  }

  Future<List<AzkarItemModel>> loadItems(String categoryKey) {
    return _loadList(
      '${AppAssets.azkarDir}$categoryKey.json',
      AzkarItemModel.fromJson,
    );
  }

  Future<List<T>> _loadList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final raw = await _bundle.loadString(path);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw FormatException('Expected a JSON array in $path');
    }
    return decoded
        .map((entry) => fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
