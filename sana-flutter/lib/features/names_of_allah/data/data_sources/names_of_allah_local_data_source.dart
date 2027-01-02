import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

/// Reads the bundled 99 Names of Allah JSON asset. Throws on missing or
/// corrupt assets; the repository catches and converts to a [Failure].
final class NamesOfAllahLocalDataSource {
  const NamesOfAllahLocalDataSource(this._bundle);

  final AssetBundle _bundle;

  Future<List<NameOfAllahModel>> loadAll() async {
    final raw = await _bundle.loadString(AppAssets.namesOfAllah);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException(
        'Expected a JSON array in ${AppAssets.namesOfAllah}',
      );
    }
    return [
      for (final entry in decoded)
        if (entry is Map<String, dynamic>)
          NameOfAllahModel.fromJson(entry)
        else
          throw const FormatException(
            'Expected each entry in ${AppAssets.namesOfAllah} to be a JSON object',
          ),
    ];
  }
}
