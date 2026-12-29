import 'package:sana/core/services/share/image_share_constants.dart';
import 'package:sana/core/services/share/image_share_layout_result.dart';

/// Measures content against a single-image share frame and picks the largest
/// font size that fits.
final class ImageShareMeasurer {
  const ImageShareMeasurer();

  double get contentWidth =>
      ImageShareConstants.cardWidth -
      (ImageShareConstants.horizontalPadding * 2);

  double get maxContentHeight =>
      ImageShareConstants.maxCardHeight -
      (ImageShareConstants.verticalPadding * 2);

  ImageShareLayoutResult measure({
    required double chromeHeight,
    required double Function(double fontSize) measureTextHeight,
    double maxFontSize = ImageShareConstants.maxFontSize,
    double minFontSize = ImageShareConstants.minFontSize,
    double fontStep = ImageShareConstants.fontStep,
  }) {
    final availableForText = (maxContentHeight - chromeHeight).clamp(
      0.0,
      maxContentHeight,
    );

    if (availableForText <= 0) {
      return ImageShareLayoutResult(
        fitsFrame: false,
        fontSize: minFontSize,
        cardHeight: ImageShareConstants.maxCardHeight,
        estimatedHeight: chromeHeight,
        availableHeight: maxContentHeight,
      );
    }

    var lastHeight = 0.0;
    for (var size = maxFontSize; size >= minFontSize; size -= fontStep) {
      final measured = measureTextHeight(size);
      lastHeight = measured;
      if (measured <= availableForText) {
        final contentTotal = chromeHeight + measured;
        final snugHeight =
            (contentTotal + (ImageShareConstants.verticalPadding * 2)).clamp(
              0.0,
              ImageShareConstants.maxCardHeight,
            );
        return ImageShareLayoutResult(
          fitsFrame: true,
          fontSize: size,
          cardHeight: snugHeight,
          estimatedHeight: contentTotal,
          availableHeight: maxContentHeight,
        );
      }
    }

    return ImageShareLayoutResult(
      fitsFrame: false,
      fontSize: minFontSize,
      cardHeight: ImageShareConstants.maxCardHeight,
      estimatedHeight: chromeHeight + lastHeight,
      availableHeight: maxContentHeight,
    );
  }
}
