import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/quran/domain/entities/ayah_share_item.dart';
import 'package:sana/features/quran/domain/utils/ayah_share_sorter.dart';
import 'package:sana/features/quran/presentation/cubits/ayah_share/ayah_share_state.dart';
import 'package:sana/features/quran/services/ayah_share_export_service.dart';
import 'package:sana/features/quran/services/ayah_share_measurer.dart';

/// Coordinates single-image ayah share preview state (theme toggle, frame
/// measurement, and export/share status).
final class AyahShareCubit extends Cubit<AyahShareState> {
  AyahShareCubit({
    required List<AyahShareItem> items,
    required bool initialIsDark,
    required this._exportService,
    AyahShareMeasurer measurer = const AyahShareMeasurer(),
  }) : super(_buildInitial(items, initialIsDark, measurer));

  final AyahShareExportService _exportService;

  static AyahSharePreview _buildInitial(
    List<AyahShareItem> items,
    bool initialIsDark,
    AyahShareMeasurer measurer,
  ) {
    final sorted = AyahShareSorter.sortAndDeduplicate(items);
    final layout = measurer.measure(sorted);
    return AyahSharePreview(
      items: sorted,
      isDark: initialIsDark,
      layout: layout,
    );
  }

  void setDarkMode(bool isDark) {
    if (state is AyahShareExporting || state.isDark == isDark) return;
    emit(
      AyahSharePreview(
        items: state.items,
        isDark: isDark,
        layout: state.layout,
      ),
    );
  }

  Future<void> shareImage({
    required Future<Result<Uint8List>> Function() capturePng,
    required String fileName,
  }) async {
    if (state is AyahShareExporting || !state.layout.fitsFrame) return;

    emit(
      AyahShareExporting(
        items: state.items,
        isDark: state.isDark,
        layout: state.layout,
      ),
    );

    final captured = await capturePng();
    if (isClosed) return;

    switch (captured) {
      case FailureResult(:final failure):
        emit(
          AyahShareFailed(
            items: state.items,
            isDark: state.isDark,
            layout: state.layout,
            failure: failure,
          ),
        );
      case Success(value: final bytes):
        final shared = await _exportService.sharePng(
          pngBytes: bytes,
          fileName: fileName,
        );
        if (isClosed) return;
        switch (shared) {
          case Success():
            emit(
              AyahShareExported(
                items: state.items,
                isDark: state.isDark,
                layout: state.layout,
              ),
            );
          case FailureResult(:final failure):
            emit(
              AyahShareFailed(
                items: state.items,
                isDark: state.isDark,
                layout: state.layout,
                failure: failure,
              ),
            );
        }
    }
  }
}
