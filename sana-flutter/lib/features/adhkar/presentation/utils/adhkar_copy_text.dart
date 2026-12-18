/// Builds the formatted text copied from a reader card (spec Part 1): the
/// category title, the zikr text, and the labeled virtue when present,
/// each as its own quoted block.
String buildAdhkarCopyText({
  required String categoryTitle,
  required String zikrText,
  required String virtueLabel,
  String? virtue,
}) {
  final title = categoryTitle.trim();
  final trimmedVirtue = virtue?.trim();
  final sections = [
    if (title.isNotEmpty) '«$title»',
    '«$zikrText»',
    if (trimmedVirtue != null && trimmedVirtue.isNotEmpty)
      '«$virtueLabel: $trimmedVirtue»',
  ];
  return sections.join('\n\n');
}
