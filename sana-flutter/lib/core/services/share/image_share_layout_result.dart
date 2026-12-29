/// Result of measuring whether share-card content fits inside one image frame.
final class ImageShareLayoutResult {
  const ImageShareLayoutResult({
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
