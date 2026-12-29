import 'package:flutter/material.dart';

abstract final class AppFontsFamily {
  static const String ui = 'Cairo';
  static const String quran = 'AmiriQuran';
  static const String hafs = 'hafs';
  static const String quranLibraryPackage = 'quran_library';

  /// Surah-name calligraphy font bundled by `quran_library` (renders surah
  /// number glyphs as the ornamental surah name).
  static const String surahName = 'surahName';
}

enum UiFontWeight {
  w200(FontWeight.w200),
  w300(FontWeight.w300),
  w400(FontWeight.w400),
  w500(FontWeight.w500),
  w600(FontWeight.w600),
  w700(FontWeight.w700),
  w800(FontWeight.w800),
  w900(FontWeight.w900);

  const UiFontWeight(this.weight);

  final FontWeight weight;
}

enum QuranFontWeight {
  w400(FontWeight.w400);

  const QuranFontWeight(this.weight);

  final FontWeight weight;
}
