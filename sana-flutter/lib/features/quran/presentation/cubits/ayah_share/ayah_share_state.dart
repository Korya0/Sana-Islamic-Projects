import 'package:sana/core/error/failure.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_layout_result.dart';

sealed class AyahShareState {
  const AyahShareState({
    required this.items,
    required this.isDark,
    required this.layout,
  });

  final List<AyahShareItem> items;
  final bool isDark;
  final AyahShareLayoutResult layout;
}

final class AyahSharePreview extends AyahShareState {
  const AyahSharePreview({
    required super.items,
    required super.isDark,
    required super.layout,
  });
}

final class AyahShareExporting extends AyahShareState {
  const AyahShareExporting({
    required super.items,
    required super.isDark,
    required super.layout,
  });
}

final class AyahShareExported extends AyahShareState {
  const AyahShareExported({
    required super.items,
    required super.isDark,
    required super.layout,
  });
}

final class AyahShareFailed extends AyahShareState {
  const AyahShareFailed({
    required super.items,
    required super.isDark,
    required super.layout,
    required this.failure,
  });

  final Failure failure;
}
