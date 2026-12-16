import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/features/adhkar/data/constants/azkar_item_keys.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

/// Manual JSON mapping for one `assets/json/azkar/<key>.json` item.
class AzkarItemModel extends AzkarItem {
  const AzkarItemModel({
    required super.id,
    required super.text,
    required super.targetCount,
    super.description,
    super.audioAsset,
  });

  factory AzkarItemModel.fromJson(Map<String, dynamic> json) {
    final count = json[AzkarItemKeys.countField];
    return AzkarItemModel(
      id: (json[AzkarItemKeys.idField] as num).toInt(),
      text: json[AzkarItemKeys.textField] as String,
      description: json[AzkarItemKeys.descriptionField] as String?,
      targetCount: count is num ? count.toInt() : 1,
      audioAsset: _normalizeAudioAsset(
        json[AzkarItemKeys.audioField] as String?,
      ),
    );
  }

  /// Bundled JSON stores `audio/azkar/...`; playback needs the full
  /// `assets/audio/azkar/...` asset path.
  static String? _normalizeAudioAsset(String? audio) {
    if (audio == null || audio.isEmpty) return null;
    return audio.startsWith(AppAssets.assetsRoot)
        ? audio
        : '${AppAssets.assetsRoot}$audio';
  }

  Map<String, dynamic> toJson() => {
    AzkarItemKeys.idField: id,
    AzkarItemKeys.textField: text,
    AzkarItemKeys.countField: targetCount,
    if (description != null) AzkarItemKeys.descriptionField: description,
    if (audioAsset != null) AzkarItemKeys.audioField: audioAsset,
  };
}
