import 'package:sana/core/theme/app_spacing.dart';

/// Rendered reading font size per settings step (index = step). The step
/// range itself is a domain rule in `ReadingSettingsLimits`; the sizes are
/// presentation, owned by the adhkar feature.
abstract final class ReadingFontSizes {
  static const List<double> scale = [
    AppSpacing.f16,
    AppSpacing.f20,
    AppSpacing.f24,
    AppSpacing.f28,
    AppSpacing.f32,
  ];
}
