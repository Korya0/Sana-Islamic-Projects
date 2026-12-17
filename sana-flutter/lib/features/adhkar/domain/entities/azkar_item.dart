/// One zikr inside an [AzkarCategory] (spec Parts 1, 6, 7).
class AzkarItem {
  const AzkarItem({
    required this.id,
    required this.text,
    required this.targetCount,
    this.description,
    this.audioAsset,
  });

  /// Globally unique bundled id (1..96 in bundled order).
  final int id;

  /// Stored text, rendered unchanged (presentation lives in the data).
  final String text;

  /// Optional virtue/explanation shown below the divider.
  final String? description;

  /// Repetitions needed to complete this item in a reading session.
  final int targetCount;

  /// Full asset path of the bundled recording, or null when silent.
  final String? audioAsset;

  AzkarItem copyWith({
    String? text,
    String? Function()? description,
    int? targetCount,
    String? Function()? audioAsset,
  }) => AzkarItem(
    id: id,
    text: text ?? this.text,
    description: description == null ? this.description : description(),
    targetCount: targetCount ?? this.targetCount,
    audioAsset: audioAsset == null ? this.audioAsset : audioAsset(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarItem &&
          other.id == id &&
          other.text == text &&
          other.description == description &&
          other.targetCount == targetCount &&
          other.audioAsset == audioAsset;

  @override
  int get hashCode =>
      Object.hash(id, text, description, targetCount, audioAsset);

  @override
  String toString() => 'AzkarItem(id: $id, targetCount: $targetCount)';
}
