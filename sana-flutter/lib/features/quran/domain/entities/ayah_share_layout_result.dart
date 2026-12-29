/// Result of measuring whether the selected ayahs fit inside one share image.
final class AyahShareLayoutResult {
  const AyahShareLayoutResult({
    required this.fitsFrame,
    required this.fontSize,
    required this.cardHeight,
    required this.estimatedHeight,
    required this.availableHeight,
  });

  final bool fitsFrame;
  final double fontSize;
  final double cardHeight;
  final double estimatedHeight;
  final double availableHeight;
}
