/// Builds the formatted text copied from a reader card: the category title and
/// the zikr text, each as its own quoted block.
String buildAdhkarCopyText({
  required String categoryTitle,
  required String zikrText,
}) {
  final title = categoryTitle.trim();
  final sections = [
    if (title.isNotEmpty) '«$title»',
    '«$zikrText»',
  ];
  return sections.join('\n\n');
}
