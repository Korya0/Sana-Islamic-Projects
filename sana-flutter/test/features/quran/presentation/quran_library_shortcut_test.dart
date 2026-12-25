import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

void main() {
  test('maps shortcuts correctly for the 3-tab full library bar', () {
    expect(QuranLibraryShortcut.tab.tabIndexFor(3), 0);
    expect(QuranLibraryShortcut.quranSearch.tabIndexFor(3), 1);
    expect(QuranLibraryShortcut.quranBookmarks.tabIndexFor(3), 2);
  });

  test('maps shortcuts correctly for the 2-tab single-surah bar', () {
    expect(QuranLibraryShortcut.tab.tabIndexFor(2), isNull);
    expect(QuranLibraryShortcut.quranSearch.tabIndexFor(2), 0);
    expect(QuranLibraryShortcut.quranBookmarks.tabIndexFor(2), 1);
  });
}
