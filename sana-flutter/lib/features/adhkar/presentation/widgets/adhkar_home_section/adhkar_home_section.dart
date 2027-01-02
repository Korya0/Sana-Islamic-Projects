import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_menu_tile.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_shortcuts.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_section_sheets.dart';

const int _kGridColumns = 4;

/// Adhkar home section: header with a direct `+ إضافة ذكر` action and a
/// single unified `AppCard` whose internal grid scrolls (matching Names of
/// Allah). Library sections load their JSON lazily when tapped.
class AdhkarHomeSection extends StatelessWidget {
  const AdhkarHomeSection({
    required this.onCategoryTap,
    required this.onCategoryLongPress,
    required this.onAddCategoryTap,
    super.key,
  });

  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory> onCategoryLongPress;
  final VoidCallback onAddCategoryTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is CategoriesLoaded &&
              current is CategoriesLoaded &&
              (!listEquals(previous.categories, current.categories) ||
                  !listEquals(previous.favoriteKeys, current.favoriteKeys))),
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(onAddCategoryTap: onAddCategoryTap),
          const AppGap(AppSpacing.s8),
          Expanded(
            child: switch (state) {
              CategoriesInitial() ||
              CategoriesLoading() => const AppDelayedSkeleton(
                loading: true,
                skeleton: _GridSkeleton(),
                child: SizedBox.shrink(),
              ),
              CategoriesFailed(:final failure) => AppStateContent.error(
                context,
                message: failure.message(context.l10n),
                onRetry: () => context.read<CategoriesCubit>().load(),
              ),
              CategoriesLoaded() => _UnifiedGridCard(
                shortcuts: resolveAdhkarHomeShortcuts(
                  categories: state.categories,
                  favoriteKeys: state.favoriteKeys,
                  l10n: context.l10n,
                ),
                onShortcutTap: (shortcut) => _handleTap(context, shortcut),
                onShortcutLongPress: (shortcut) => _handleLongPress(shortcut),
              ),
            },
          ),
        ],
      ),
    );
  }

  void _handleTap(BuildContext context, AdhkarHomeShortcut shortcut) {
    switch (shortcut) {
      case CategoryShortcut(:final category):
        onCategoryTap(category);
      case SectionShortcut(:final sectionKey, :final label):
        switch (sectionKey) {
          case adhkarHisnMuslimKey:
            unawaited(_openHisnSheet(context));
          case adhkarQuranDuasKey:
            unawaited(_openQuranSheet(context));
          default:
            unawaited(_openShelfSheet(context, sectionKey, label));
        }
    }
  }

  void _handleLongPress(AdhkarHomeShortcut shortcut) {
    if (shortcut case CategoryShortcut(:final category, :final isDefaultPinned)
        when !isDefaultPinned) {
      onCategoryLongPress(category);
    }
  }

  Future<void> _openHisnSheet(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    unawaited(cubit.ensureGroupsLoaded());
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarHisnMuslim,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: AdhkarHisnSheetBody(
          onRetry: () => unawaited(cubit.ensureGroupsLoaded()),
          onCategoryTap: (category) {
            context.popRoot();
            onCategoryTap(category);
          },
          onCategoryPinPressed: (category) =>
              unawaited(cubit.toggleFavorite(category.key)),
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
    unawaited(cubit.ensureShelvesLoaded());
    await AppBottomSheet.show<void>(
      context,
      title: title,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: AdhkarShelfSheetBody(
          shelfId: shelfId,
          onRetry: () => unawaited(cubit.ensureShelvesLoaded()),
          onCategoryTap: (category) {
            context.popRoot();
            onCategoryTap(category);
          },
          onCategoryPinPressed: (category) =>
              unawaited(cubit.toggleFavorite(category.key)),
        ),
      ),
    );
  }

  Future<void> _openQuranSheet(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    unawaited(cubit.ensureSurahsLoaded());
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarQuranDuas,
      body: BlocProvider<CategoriesCubit>.value(
        value: cubit,
        child: AdhkarQuranSheetBody(
          onRetry: () => unawaited(cubit.ensureSurahsLoaded()),
          onSurahTap: (surah) {
            context.popRoot();
            onCategoryTap(
              AzkarCategory(
                key: surah.key,
                title: surah.title,
                cardTitle: surah.name,
                kind: AzkarCategoryKind.quran,
              ),
            );
          },
          onSurahPinPressed: (surah) =>
              unawaited(cubit.toggleFavorite(surah.key)),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAddCategoryTap});

  final VoidCallback onAddCategoryTap;

  @override
  Widget build(BuildContext context) {
    return AppSectionHeader(
      title: context.l10n.adhkarSectionTitle,
      trailingMaxWidth: null,
      trailing: AppTextButton(
        buttonKey: const ValueKey('adhkar_add_category_header'),
        label: context.l10n.adhkarAddCategory,
        leadingIcon: AppIcons.add,
        textStyle: AppTextStyles.font14W700Brand(context),
        onPressed: onAddCategoryTap,
      ),
    );
  }
}

class _UnifiedGridCard extends StatelessWidget {
  const _UnifiedGridCard({
    required this.shortcuts,
    required this.onShortcutTap,
    required this.onShortcutLongPress,
  });

  final List<AdhkarHomeShortcut> shortcuts;
  final ValueChanged<AdhkarHomeShortcut> onShortcutTap;
  final ValueChanged<AdhkarHomeShortcut> onShortcutLongPress;

  @override
  Widget build(BuildContext context) {
    final categories = <AdhkarHomeShortcut>[
      for (final s in shortcuts)
        if (s is CategoryShortcut) s,
    ];
    final sections = <AdhkarHomeShortcut>[
      for (final s in shortcuts)
        if (s is SectionShortcut) s,
    ];
    final cellHeight =
        AppSpacing.s16 * 2 +
        AppSpacing.icon24 +
        AppSpacing.s4 +
        MediaQuery.textScalerOf(context).scale(AppSpacing.f12) *
            AppConstants.lh13;
    final slotCount =
        ((categories.length + _kGridColumns - 1) ~/ _kGridColumns) *
        _kGridColumns;

    return AppCard(
      padding: EdgeInsetsDirectional.zero,
      child: CustomScrollView(
        slivers: [
          if (categories.isNotEmpty)
            SliverToBoxAdapter(
              child: ColoredBox(
                color: context.colors.dividerColor,
                child: GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsetsDirectional.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _kGridColumns,
                    mainAxisExtent: cellHeight,
                    mainAxisSpacing: AppSpacing.bw1,
                    crossAxisSpacing: 0,
                  ),
                  itemCount: slotCount,
                  itemBuilder: (context, index) => ColoredBox(
                    color: context.colors.secondaryScaffoldBackgroundColor,
                    child: index < categories.length
                        ? _ShortcutGridCell(
                            shortcut: categories[index],
                            hasEndDivider:
                                index % _kGridColumns != _kGridColumns - 1,
                            onTap: () => onShortcutTap(categories[index]),
                            onLongPress: () =>
                                onShortcutLongPress(categories[index]),
                          )
                        : const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          if (categories.isNotEmpty && sections.isNotEmpty)
            const SliverToBoxAdapter(child: AppDivider()),
          if (sections.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.s8,
                ),
                child: AppMenuList(
                  children: [
                    for (final section in sections)
                      AppListTile(
                        title: section.label,
                        trailing: Icon(
                          AppIcons.chevronStart,
                          size: AppSpacing.icon20,
                          color: context.colors.iconSecondary,
                        ),
                        onPressed: () => onShortcutTap(section),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShortcutGridCell extends StatelessWidget {
  const _ShortcutGridCell({
    required this.shortcut,
    required this.hasEndDivider,
    required this.onTap,
    required this.onLongPress,
  });

  final AdhkarHomeShortcut shortcut;
  final bool hasEndDivider;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AppPressable(
            onPressed: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: AppSpacing.icon24,
                    child: Center(child: shortcut.icon(context)),
                  ),
                  const AppGap(AppSpacing.s4),
                  Expanded(
                    child: Center(
                      child: AppMarqueeText(
                        text: shortcut.label,
                        style: AppTextStyles.font12W700PrimaryLabel(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (shortcut.isPinned && !shortcut.isDefaultPinned)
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
          const PositionedDirectional(
            top: AppSpacing.s8,
            bottom: AppSpacing.s8,
            end: 0,
            child: IgnorePointer(child: AppDivider.vertical()),
          ),
      ],
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    final placeholder = List<AdhkarHomeShortcut>.filled(
      AppConstants.adhkarSkeletonCells,
      const SectionShortcut(
        sectionKey: '',
        label: '',
        iconData: AppIcons.bookmark,
      ),
    );
    return AppSkeleton(
      child: _UnifiedGridCard(
        shortcuts: placeholder,
        onShortcutTap: (_) {},
        onShortcutLongPress: (_) {},
      ),
    );
  }
}
