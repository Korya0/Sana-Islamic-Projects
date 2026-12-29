/// Constants for the shared image-sharing pipeline.
abstract final class ImageShareConstants {
  ImageShareConstants._();

  static const String pngMimeType = 'image/png';
  static const String pngExtension = '.png';
  static const double defaultPixelRatio = 2.0;

  // Ayah delimiter ornaments (Mushaf style).
  static const String ayahEndOpen = '\uFD3F';
  static const String ayahEndClose = '\uFD3E';

  // Social-media friendly logical canvas width (1080px); height fits content
  // tightly with no wasted space, capped at standard 9:16 story height (1920px).
  static const double cardWidth = 1080;
  static const double maxCardHeight = 1920;
  static const double horizontalPadding = 72;
  static const double verticalPadding = 64;

  // Readable font bounds (logical card pixels).
  static const double maxFontSize = 60;
  static const double minFontSize = 30;
  static const double fontStep = 2;

  // Bottom sheet preview cap.
  static const double previewMaxHeight = 400;
}
