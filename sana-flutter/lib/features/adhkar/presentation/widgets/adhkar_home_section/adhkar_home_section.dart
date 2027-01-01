import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/l10n/generated/app_localizations.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/controls/app_menu_tile.dart';
import 'package:sana/core/widgets/app_delayed_skeleton.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_category_ids.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_category_icon.dart';

const double _kHomeErrorHeight = 320;
const List<String> _kDefaultShortcutKeys = <String>[
  AdhkarCategoryIds.morning,
  AdhkarCategoryIds.evening,
  AdhkarCategoryIds.sleep,
  AdhkarCategoryIds.afterPrayer,
];
const String _kQuranDuasPinKey = 'quran_duas';
const String _kHisnMuslimPinKey = 'hisn_muslim';

/// Adhkar home section (spec-azkary): quick shortcuts + five section cards.
class AdhkarHomeSection extends StatelessWidget {
  const AdhkarHomeSection({
    required this.onCategoryTap,
    required this.onCategoryLongPress,
    required this.onAddCategoryTap,
    required this.onOptionsPressed,
    super.key,
  });

  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory> onCategoryLongPress;
  final VoidCallback onAddCategoryTap;
  final VoidCallback onOptionsPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is CategoriesLoaded &&
              current is CategoriesLoaded &&
              (!listEquals(previous.categories, current.categories) ||
                  !listEquals(previous.favoriteKeys, current.favoriteKeys) ||
                  !listEquals(previous.groups, current.groups) ||
                  !listEquals(previous.shelves, current.shelves) ||
                  !listEquals(previous.surahs, current.surahs) ||
                  previous.groupsFailure != current.groupsFailure ||
                  previous.shelvesFailure != current.shelvesFailure ||
                  previous.surahsFailure != current.surahsFailure)),
      builder: (context, state) => switch (state) {
        CategoriesInitial() || CategoriesLoading() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SectionHeader(onOptionsPressed: onOptionsPressed),
            const AppGap(AppSpacing.s8),
            AppDelayedSkeleton(
              loading: true,
              skeleton: const _LoadingSkeleton(),
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        CategoriesFailed(:final failure) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SectionHeader(onOptionsPressed: onOptionsPressed),
            const AppGap(AppSpacing.s8),
            SizedBox(
              height: _kHomeErrorHeight,
              child: AppStateContent.error(
                context,
                message: failure.message(context.l10n),
                onRetry: () => context.read<CategoriesCubit>().load(),
              ),
            ),
          ],
        ),
        CategoriesLoaded() => _Content(
          data: _HomeData.fromState(state),
          onCategoryTap: onCategoryTap,
          onCategoryLongPress: onCategoryLongPress,
          onAddCategoryTap: onAddCategoryTap,
          onOptionsPressed: onOptionsPressed,
        ),
      },
    );
  }
}

class _HomeData {
  const _HomeData({
    required this.categories,
    required this.favoriteKeys,
    required this.groups,
    required this.shelves,
    required this.surahs,
    this.groupsFailure,
    this.shelvesFailure,
    this.surahsFailure,
  });

  factory _HomeData.fromState(CategoriesLoaded state) => _HomeData(
    categories: state.categories,
    favoriteKeys: state.favoriteKeys,
    groups: state.groups,
    shelves: state.shelves,
    surahs: state.surahs,
    groupsFailure: state.groupsFailure,
    shelvesFailure: state.shelvesFailure,
    surahsFailure: state.surahsFailure,
  );

  final List<AzkarCategory> categories;
  final List<String> favoriteKeys;
  final List<AzkarGroup> groups;
  final List<AzkarShelf> shelves;
  final List<AzkarSurah> surahs;
  final Failure? groupsFailure;
  final Failure? shelvesFailure;
  final Failure? surahsFailure;

  List<AzkarCategory> get customCategories => [
    for (final c in categories)
      if (c.kind == AzkarCategoryKind.custom) c,
  ];

  AzkarShelf? shelfById(String id) {
    for (final shelf in shelves) {
      if (shelf.id == id) return shelf;
    }
    return null;
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.onOptionsPressed});
  final VoidCallback onOptionsPressed;

  @override
  Widget build(BuildContext context) {
    return AppSectionHeader(
      title: context.l10n.adhkarSectionTitle,
      trailing: AppIconButton(
        icon: AppIcons.more,
        semanticLabel: context.l10n.adhkarOptions,
        color: context.colors.iconBrand,
        onPressed: onOptionsPressed,
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.data,
    required this.onCategoryTap,
    required this.onCategoryLongPress,
    required this.onAddCategoryTap,
    required this.onOptionsPressed,
  });

  final _HomeData data;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory> onCategoryLongPress;
  final VoidCallback onAddCategoryTap;
  final VoidCallback onOptionsPressed;

  @override
  Widget build(BuildContext context) {
    final shortcuts = _resolveShortcuts(data, context.l10n);
    final sections = <_SectionEntry>[
      _SectionEntry(
        key: _kHisnMuslimPinKey,
        title: context.l10n.adhkarHisnMuslim,
        onTap: () => _openHisnSheet(context),
      ),
      _SectionEntry(
        key: 'ruqyah',
        title: context.l10n.adhkarRuqyah,
        onTap: () =>
            _openShelfSheet(context, 'ruqyah', context.l10n.adhkarRuqyah),
      ),
      _SectionEntry(
        key: 'duas',
        title: context.l10n.adhkarComprehensiveDuas,
        onTap: () => _openShelfSheet(
          context,
          'duas',
          context.l10n.adhkarComprehensiveDuas,
        ),
      ),
      _SectionEntry(
        key: 'family',
        title: context.l10n.adhkarFamilyDuas,
        onTap: () =>
            _openShelfSheet(context, 'family', context.l10n.adhkarFamilyDuas),
      ),
      _SectionEntry(
        key: _kQuranDuasPinKey,
        title: context.l10n.adhkarQuranDuas,
        onTap: () => _openQuranSheet(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SectionHeader(onOptionsPressed: onOptionsPressed),
        const AppGap(AppSpacing.s8),
        _GridCard(
          items: [
            for (final shortcut in shortcuts)
              _GridItem(
                label: shortcut.label,
                iconWidget: shortcut.icon(context),
                isPinned: data.favoriteKeys.contains(shortcut.pinKey),
                onTap: () => _onShortcutTap(context, shortcut),
                onLongPress: () => _onShortcutLongPress(context, shortcut),
              ),
            _GridItem(
              label: context.l10n.adhkarAddCategory,
              iconWidget: Icon(
                AppIcons.add,
                size: AppSpacing.icon24,
                color: context.colors.iconPrimary,
              ),
              onTap: onAddCategoryTap,
            ),
          ],
        ),
        const AppGap(AppSpacing.s12),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.s8,
            crossAxisSpacing: AppSpacing.s8,
            childAspectRatio: 2.8,
          ),
          itemCount: sections.length,
          itemBuilder: (context, index) {
            final section = sections[index];
            return AppCard(
              padding: EdgeInsetsDirectional.zero,
              child: AppPressable(
                onPressed: section.onTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s12,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      section.title,
                      textAlign: TextAlign.start,
                      style: AppTextStyles.font14W700Primary(context),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (data.customCategories.isNotEmpty) ...[
          const AppGap(AppSpacing.s12),
          Text(
            context.l10n.adhkarMyCategoriesTitle,
            style: AppTextStyles.font14W700Primary(context),
          ),
          const AppGap(AppSpacing.s8),
          _GridCard(
            items: [
              for (final category in data.customCategories)
                _GridItem(
                  label: category.cardTitle.isNotEmpty
                      ? category.cardTitle
                      : category.title,
                  iconWidget: adhkarCategoryIconWidget(
                    category.key,
                    size: AppSpacing.icon24,
                    color: context.colors.iconPrimary,
                  ),
                  isPinned: data.favoriteKeys.contains(category.key),
                  onTap: () => onCategoryTap(category),
                  onLongPress: () => onCategoryLongPress(category),
                ),
            ],
          ),
        ],
      ],
    );
  }

  void _onShortcutTap(BuildContext context, _Shortcut shortcut) {
    switch (shortcut) {
      case _CategoryShortcut(:final category):
        if (category.kind == AzkarCategoryKind.collection) {
          final shelf = _shelfContainingCategory(category.key);
          if (shelf != null) {
            _openShelfSheet(context, shelf.id, shelf.title);
            return;
          }
        }
        onCategoryTap(category);
      case _ShelfShortcut(:final shelf):
        _openShelfSheet(context, shelf.id, shelf.title);
      case _QuranShortcut():
        _openQuranSheet(context);
      case _HisnShortcut():
        _openHisnSheet(context);
    }
  }

  AzkarShelf? _shelfContainingCategory(String categoryKey) {
    for (final shelf in data.shelves) {
      for (final category in shelf.categories) {
        if (category.key == categoryKey) return shelf;
      }
    }
    return null;
  }

  void _onShortcutLongPress(BuildContext context, _Shortcut shortcut) {
    switch (shortcut) {
      case _CategoryShortcut(:final category):
        if (data.favoriteKeys.isEmpty &&
            _kDefaultShortcutKeys.contains(category.key)) {
          return;
        }
        onCategoryLongPress(category);
      case _ShelfShortcut():
      case _QuranShortcut():
      case _HisnShortcut():
        return;
    }
  }

  Future<void> _openHisnSheet(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    final state = cubit.state;
    if (state is! CategoriesLoaded) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarHisnMuslim,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: _HisnSheetBody(
          groups: state.groups,
          categories: data.categories,
          failure: state.groupsFailure,
          onRetry: () => cubit.load(),
          onCategoryTap: (category) {
            Navigator.of(context, rootNavigator: true).pop();
            onCategoryTap(category);
          },
          onCategoryPinPressed: (category) {
            unawaited(cubit.toggleFavorite(category.key));
          },
        ),
      ),
    );
  }

  Future<void> _openShelfSheet(
    BuildContext context,
    String shelfId,
    String title,
  ) async {
    final cubit = context.read<CategoriesCubit>();
    final state = cubit.state;
    if (state is! CategoriesLoaded) return;
    final shelf = state.shelfById(shelfId);
    await AppBottomSheet.show<void>(
      context,
      title: title,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: _ShelfSheetBody(
          shelf: shelf,
          failure: state.shelvesFailure,
          onRetry: () => cubit.load(),
          onCategoryTap: (category) {
            Navigator.of(context, rootNavigator: true).pop();
            onCategoryTap(category);
          },
          onCategoryPinPressed: (category) {
            unawaited(cubit.toggleFavorite(category.key));
          },
        ),
      ),
    );
  }

  Future<void> _openQuranSheet(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    final state = cubit.state;
    if (state is! CategoriesLoaded) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarQuranDuas,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: _QuranSheetBody(
          surahs: state.surahs,
          failure: state.surahsFailure,
          onRetry: () => cubit.load(),
          onSurahTap: (surah) {
            Navigator.of(context, rootNavigator: true).pop();
            onCategoryTap(
              AzkarCategory(
                key: surah.key,
                title: surah.title,
                cardTitle: surah.name,
                kind: AzkarCategoryKind.quran,
              ),
            );
          },
          onSurahPinPressed: (surah) {
            unawaited(cubit.toggleFavorite(surah.key));
          },
        ),
      ),
    );
  }
}

class _SectionEntry {
  const _SectionEntry({
    required this.key,
    required this.title,
    required this.onTap,
  });
  final String key;
  final String title;
  final VoidCallback onTap;
}

class _GridItem {
  const _GridItem({
    required this.label,
    required this.onTap,
    this.iconWidget,
    this.onLongPress,
    this.isPinned = false,
  });
  final String label;
  final Widget? iconWidget;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isPinned;
}

class _GridCard extends StatelessWidget {
  const _GridCard({required this.items});
  final List<_GridItem> items;

  @override
  Widget build(BuildContext context) {
    final cellHeight =
        AppSpacing.s16 * 2 +
        AppSpacing.icon24 +
        AppSpacing.s4 +
        MediaQuery.textScalerOf(context).scale(AppSpacing.f12) *
            AppConstants.lh13;
    final slotCount = ((items.length + 3 - 1) ~/ 3) * 3;

    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s6,
        AppConstants.zero,
        AppSpacing.s6,
        AppConstants.zero,
      ),
      child: ColoredBox(
        color: context.colors.dividerColor,
        child: GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: cellHeight,
            mainAxisSpacing: AppSpacing.bw1,
            crossAxisSpacing: 0,
          ),
          itemCount: slotCount,
          itemBuilder: (context, index) => ColoredBox(
            color: context.colors.secondaryScaffoldBackgroundColor,
            child: index < items.length
                ? _GridCell(
                    item: items[index],
                    hasEndDivider: index % 3 != 3 - 1,
                  )
                : const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({required this.item, required this.hasEndDivider});
  final _GridItem item;
  final bool hasEndDivider;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AppPressable(
            onPressed: item.onTap,
            onLongPress: item.onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (item.iconWidget != null) ...[
                    SizedBox(
                      height: AppSpacing.icon24,
                      child: Center(child: item.iconWidget),
                    ),
                    const AppGap(AppSpacing.s4),
                  ],
                  Expanded(
                    child: Center(
                      child: AppMarqueeText(
                        text: item.label,
                        style: AppTextStyles.font12W700PrimaryLabel(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (item.isPinned)
          PositionedDirectional(
            top: AppSpacing.s4,
            end: AppSpacing.s4,
            child: Icon(
              AppIcons.bookmark,
              size: AppSpacing.icon16,
              color: context.colors.iconBrand,
            ),
          ),
        if (hasEndDivider)
          PositionedDirectional(
            top: AppSpacing.s8,
            bottom: AppSpacing.s8,
            end: 0,
            child: const IgnorePointer(child: AppVerticalDivider()),
          ),
      ],
    );
  }
}

class _HisnSheetBody extends StatelessWidget {
  const _HisnSheetBody({
    required this.groups,
    required this.categories,
    required this.onCategoryTap,
    required this.onRetry,
    this.onCategoryPinPressed,
    this.failure,
  });

  final List<AzkarGroup> groups;
  final List<AzkarCategory> categories;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory>? onCategoryPinPressed;
  final VoidCallback onRetry;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    if (failure != null) {
      return _SheetError(failure: failure!, onRetry: onRetry);
    }
    if (groups.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.s16),
        child: Center(
          child: Text(
            context.l10n.adhkarEmptyItems,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
      );
    }
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        final favorites = state is CategoriesLoaded
            ? state.favoriteKeys
            : const <String>[];
        return Padding(
          padding: EdgeInsetsDirectional.zero,
          child: AppMenuList(
            children: [
              for (final group in groups)
                ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  backgroundColor: Colors.transparent,
                  collapsedBackgroundColor: Colors.transparent,
                  title: Text(
                    group.title,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  children: [
                    ColoredBox(
                      color: context.colors.scaffoldBackgroundColor,
                      child: AppMenuList(
                        children: [
                          for (final category in categories.where(
                            (c) =>
                                c.groupId == group.id &&
                                c.kind == AzkarCategoryKind.builtIn,
                          ))
                            AppListTile(
                              title: category.title,
                              onPressed: () => onCategoryTap(category),
                              trailing: onCategoryPinPressed == null
                                  ? null
                                  : AppIconButton(
                                      icon: AppIcons.bookmark,
                                      onPressed: () =>
                                          onCategoryPinPressed!(category),
                                      color: favorites.contains(category.key)
                                          ? context.colors.iconBrand
                                          : context.colors.iconSecondary,
                                      size: AppSpacing.icon20,
                                      semanticLabel:
                                          favorites.contains(category.key)
                                          ? context.l10n.adhkarFavoriteUnpin
                                          : context.l10n.adhkarFavoritePin,
                                      tooltip: favorites.contains(category.key)
                                          ? context.l10n.adhkarFavoriteUnpin
                                          : context.l10n.adhkarFavoritePin,
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ShelfSheetBody extends StatelessWidget {
  const _ShelfSheetBody({
    required this.shelf,
    required this.onCategoryTap,
    required this.onRetry,
    this.onCategoryPinPressed,
    this.failure,
  });

  final AzkarShelf? shelf;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory>? onCategoryPinPressed;
  final VoidCallback onRetry;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    if (failure != null) {
      return _SheetError(failure: failure!, onRetry: onRetry);
    }
    if (shelf == null || shelf!.categories.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.s16),
        child: Center(
          child: Text(
            context.l10n.adhkarEmptyItems,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
      );
    }
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        final favorites = state is CategoriesLoaded
            ? state.favoriteKeys
            : const <String>[];
        return Padding(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppMenuList(
                children: [
                  for (final category in shelf!.categories)
                    AppListTile(
                      title: category.title,
                      onPressed: () => onCategoryTap(category),
                      trailing: onCategoryPinPressed == null
                          ? null
                          : AppIconButton(
                              icon: AppIcons.bookmark,
                              onPressed: () => onCategoryPinPressed!(category),
                              color: favorites.contains(category.key)
                                  ? context.colors.iconBrand
                                  : context.colors.iconSecondary,
                              size: AppSpacing.icon20,
                              semanticLabel: favorites.contains(category.key)
                                  ? context.l10n.adhkarFavoriteUnpin
                                  : context.l10n.adhkarFavoritePin,
                              tooltip: favorites.contains(category.key)
                                  ? context.l10n.adhkarFavoriteUnpin
                                  : context.l10n.adhkarFavoritePin,
                            ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuranSheetBody extends StatelessWidget {
  const _QuranSheetBody({
    required this.surahs,
    required this.onSurahTap,
    required this.onRetry,
    this.onSurahPinPressed,
    this.failure,
  });

  final List<AzkarSurah> surahs;
  final ValueChanged<AzkarSurah> onSurahTap;
  final ValueChanged<AzkarSurah>? onSurahPinPressed;
  final VoidCallback onRetry;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    if (failure != null) {
      return _SheetError(failure: failure!, onRetry: onRetry);
    }
    if (surahs.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.s16),
        child: Center(
          child: Text(
            context.l10n.adhkarEmptyItems,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
      );
    }
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        final favorites = state is CategoriesLoaded
            ? state.favoriteKeys
            : const <String>[];
        return Padding(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppMenuList(
                children: [
                  for (final surah in surahs)
                    AppListTile(
                      title: surah.title,
                      onPressed: () => onSurahTap(surah),
                      trailing: onSurahPinPressed == null
                          ? null
                          : AppIconButton(
                              icon: AppIcons.bookmark,
                              onPressed: () => onSurahPinPressed!(surah),
                              color: favorites.contains(surah.key)
                                  ? context.colors.iconBrand
                                  : context.colors.iconSecondary,
                              size: AppSpacing.icon20,
                              semanticLabel: favorites.contains(surah.key)
                                  ? context.l10n.adhkarFavoriteUnpin
                                  : context.l10n.adhkarFavoritePin,
                              tooltip: favorites.contains(surah.key)
                                  ? context.l10n.adhkarFavoriteUnpin
                                  : context.l10n.adhkarFavoritePin,
                            ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetError extends StatelessWidget {
  const _SheetError({required this.failure, required this.onRetry});
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s16,
        AppSpacing.s16,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      child: AppStateContent.error(
        context,
        message: failure.message(context.l10n),
        onRetry: () {
          Navigator.of(context, rootNavigator: true).pop();
          onRetry();
        },
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSkeleton(
          child: SizedBox(height: AppSpacing.h52, width: double.infinity),
        ),
        AppGap(AppSpacing.s8),
        AppSkeleton(
          child: SizedBox(height: AppSpacing.h52, width: double.infinity),
        ),
        AppGap(AppSpacing.s8),
        AppSkeleton(
          child: SizedBox(height: AppSpacing.h52, width: double.infinity),
        ),
      ],
    );
  }
}

sealed class _Shortcut {
  const _Shortcut();
  String get label;
  String get pinKey;
  Widget icon(BuildContext context);
}

const Map<String, String> _kShortcutShortLabels = <String, String>{
  AdhkarCategoryIds.morning: 'الصباح',
  AdhkarCategoryIds.evening: 'المساء',
  AdhkarCategoryIds.sleep: 'النوم',
  AdhkarCategoryIds.afterPrayer: 'بعد الصلاة',
};

final class _CategoryShortcut extends _Shortcut {
  const _CategoryShortcut(this.category);
  final AzkarCategory category;
  @override
  String get label =>
      _kShortcutShortLabels[category.key] ??
      (category.cardTitle.isNotEmpty ? category.cardTitle : category.title);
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

final class _ShelfShortcut extends _Shortcut {
  const _ShelfShortcut(this.shelf);
  final AzkarShelf shelf;
  @override
  String get label => shelf.title;
  @override
  String get pinKey => shelf.id;
  @override
  Widget icon(BuildContext context) => Icon(
    AppIcons.bookmark,
    size: AppSpacing.icon24,
    color: context.colors.iconPrimary,
  );
}

final class _QuranShortcut extends _Shortcut {
  const _QuranShortcut(this.title);
  final String title;
  @override
  String get label => title;
  @override
  String get pinKey => _kQuranDuasPinKey;
  @override
  Widget icon(BuildContext context) => Icon(
    AppIcons.bookmark,
    size: AppSpacing.icon24,
    color: context.colors.iconPrimary,
  );
}

final class _HisnShortcut extends _Shortcut {
  const _HisnShortcut(this.title);
  final String title;
  @override
  String get label => title;
  @override
  String get pinKey => _kHisnMuslimPinKey;
  @override
  Widget icon(BuildContext context) => Icon(
    AppIcons.bookmark,
    size: AppSpacing.icon24,
    color: context.colors.iconPrimary,
  );
}

List<_Shortcut> _resolveShortcuts(_HomeData data, AppLocalizations l10n) {
  final byCategoryKey = {for (final c in data.categories) c.key: c};
  final byShelfId = {for (final s in data.shelves) s.id: s};

  if (data.favoriteKeys.isNotEmpty) {
    final result = <_Shortcut>[];
    for (final key in data.favoriteKeys) {
      final category = byCategoryKey[key];
      if (category != null) {
        result.add(_CategoryShortcut(category));
        continue;
      }
      final shelf = byShelfId[key];
      if (shelf != null) {
        result.add(_ShelfShortcut(shelf));
        continue;
      }
      if (key == _kQuranDuasPinKey) {
        result.add(_QuranShortcut(l10n.adhkarQuranDuas));
        continue;
      }
      if (key == _kHisnMuslimPinKey) {
        result.add(_HisnShortcut(l10n.adhkarHisnMuslim));
      }
    }
    return result;
  }

  const defaultKeys = _kDefaultShortcutKeys;
  final result = <_Shortcut>[];
  for (final key in defaultKeys) {
    final match = byCategoryKey[key];
    if (match != null) result.add(_CategoryShortcut(match));
  }
  return result;
}
