import 'package:flutter/material.dart';

import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_ids.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_category_icon.dart';

/// Default categories always shown first in the Adhkar home grid.
const List<String> adhkarDefaultShortcutKeys = <String>[
  AdhkarCategoryIds.morning,
  AdhkarCategoryIds.evening,
  AdhkarCategoryIds.sleep,
  AdhkarCategoryIds.afterPrayer,
];

const String adhkarHisnMuslimKey = 'hisn_muslim';
const String adhkarRuqyahKey = 'ruqyah';
const String adhkarComprehensiveDuasKey = 'duas';
const String adhkarFamilyDuasKey = 'family';
const String adhkarQuranDuasKey = 'quran_duas';

/// One entry rendered inside the unified Adhkar home grid.
sealed class AdhkarHomeShortcut {
  const AdhkarHomeShortcut();

  String get label;
  String get pinKey;
  bool get isPinned => false;
  bool get isDefaultPinned => false;
  Widget icon(BuildContext context);
}

final class CategoryShortcut extends AdhkarHomeShortcut {
  const CategoryShortcut(
    this.category, {
    required this.label,
    required this.isPinned,
    required this.isDefaultPinned,
  });

  final AzkarCategory category;
  @override
  final String label;
  @override
  final bool isPinned;
  @override
  final bool isDefaultPinned;

  @override
  String get pinKey => category.key;

  @override
  Widget icon(BuildContext context) => adhkarCategoryIconWidget(
    category.key,
    title: category.title,
    size: AppSpacing.icon24,
    color: context.colors.iconPrimary,
  );
}

final class SectionShortcut extends AdhkarHomeShortcut {
  const SectionShortcut({
    required this.sectionKey,
    required this.label,
    required this.iconData,
  });

  final String sectionKey;
  @override
  final String label;
  final IconData iconData;

  @override
  String get pinKey => sectionKey;

  @override
  Widget icon(BuildContext context) => Icon(
    iconData,
    size: AppSpacing.icon24,
    color: context.colors.iconPrimary,
  );
}

/// Localized short label for the 4 default categories; falls back to the
/// category's own `cardTitle` or `title`.
String shortcutLabelFor(AzkarCategory category, AppLocalizations l10n) =>
    switch (category.key) {
      AdhkarCategoryIds.morning => l10n.adhkarShortcutMorning,
      AdhkarCategoryIds.evening => l10n.adhkarShortcutEvening,
      AdhkarCategoryIds.sleep => l10n.adhkarShortcutSleep,
      AdhkarCategoryIds.afterPrayer => l10n.adhkarShortcutAfterPrayer,
      _ => category.cardTitle.isNotEmpty ? category.cardTitle : category.title,
    };

/// Builds the unified ordered list for the Adhkar home grid:
/// 1. 4 default pinned categories (always present)
/// 2. User-pinned categories (deduplicated)
/// 3. User-created custom categories (deduplicated)
/// 4. 5 main library sections (open their lazy-loaded bottom sheets)
List<AdhkarHomeShortcut> resolveAdhkarHomeShortcuts({
  required List<AzkarCategory> categories,
  required List<String> favoriteKeys,
  required AppLocalizations l10n,
}) {
  final byKey = {for (final c in categories) c.key: c};
  final seen = <String>{};
  final items = <AdhkarHomeShortcut>[];

  // 1. Default pinned categories — never disappear when user pins something else.
  for (final key in adhkarDefaultShortcutKeys) {
    final category = byKey[key];
    if (category != null && seen.add(category.key)) {
      items.add(
        CategoryShortcut(
          category,
          label: shortcutLabelFor(category, l10n),
          isPinned: true,
          isDefaultPinned: true,
        ),
      );
    }
  }

  // 2. User-pinned categories (excluding defaults and main section keys).
  const sectionKeys = {
    adhkarHisnMuslimKey,
    adhkarRuqyahKey,
    adhkarComprehensiveDuasKey,
    adhkarFamilyDuasKey,
    adhkarQuranDuasKey,
  };
  for (final key in favoriteKeys) {
    if (sectionKeys.contains(key)) continue;
    final category = byKey[key];
    if (category != null && seen.add(category.key)) {
      items.add(
        CategoryShortcut(
          category,
          label: shortcutLabelFor(category, l10n),
          isPinned: true,
          isDefaultPinned: false,
        ),
      );
    }
  }

  // 3. User-created custom categories not already shown via pins.
  for (final category in categories) {
    if (category.kind == AzkarCategoryKind.custom && seen.add(category.key)) {
      items.add(
        CategoryShortcut(
          category,
          label: shortcutLabelFor(category, l10n),
          isPinned: favoriteKeys.contains(category.key),
          isDefaultPinned: false,
        ),
      );
    }
  }

  // 4. Five main library sections (lazy-loaded on tap).
  items.addAll([
    SectionShortcut(
      sectionKey: adhkarHisnMuslimKey,
      label: l10n.adhkarHisnMuslim,
      iconData: AppIcons.bookmark,
    ),
    SectionShortcut(
      sectionKey: adhkarRuqyahKey,
      label: l10n.adhkarRuqyah,
      iconData: AppIcons.bookmark,
    ),
    SectionShortcut(
      sectionKey: adhkarComprehensiveDuasKey,
      label: l10n.adhkarComprehensiveDuas,
      iconData: AppIcons.bookmark,
    ),
    SectionShortcut(
      sectionKey: adhkarFamilyDuasKey,
      label: l10n.adhkarFamilyDuas,
      iconData: AppIcons.bookmark,
    ),
    SectionShortcut(
      sectionKey: adhkarQuranDuasKey,
      label: l10n.adhkarQuranDuas,
      iconData: AppIcons.bookmark,
    ),
  ]);

  return items;
}
