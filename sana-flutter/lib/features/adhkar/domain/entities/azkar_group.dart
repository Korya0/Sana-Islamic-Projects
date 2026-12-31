/// One group inside حصن المسلم (spec-azkary.md Part 2).
class AzkarGroup {
  const AzkarGroup({required this.id, required this.title});

  /// Stable group id, e.g. `daily`.
  final String id;

  /// Group name shown in the toggle list.
  final String title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AzkarGroup && other.id == id && other.title == title;

  @override
  int get hashCode => Object.hash(id, title);

  @override
  String toString() => 'AzkarGroup(id: $id)';
}
