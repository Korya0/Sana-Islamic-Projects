import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_delayed_skeleton.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/controls/app_pressable.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';
import 'package:sana/features/adhkar/presentation/utils/adhkar_favorites_order.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_grid.dart';

/// Adhkar section for the main home (spec Part 1): section header with
/// the options action above the categories card. Loading starts above
/// this widget (`CategoriesCubit..load()` in the route builder); taps and
/// long-presses are reported through callbacks for the router to wire.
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
                  !listEquals(previous.favoriteKeys, current.favoriteKeys))),
      builder: (context, state) => switch (state) {
        CategoriesInitial() || CategoriesLoading() => _CategoriesContent(
          categories: const [],
          onCategoryTap: (_) {},
          onAddCategoryTap: () {},
          onOptionsPressed: onOptionsPressed,
          isSkeleton: true,
        ),
        CategoriesFailed(:final failure) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionHeader(onOptionsPressed: onOptionsPressed),
            const AppGap(AppSpacing.s8),
            AppStateContent(
              icon: AppIcons.error,
              iconColor: context.colors.errorText,
              title: context.l10n.stateErrorTitle,
              message: failure.message(context.l10n),
              buttonLabel: context.l10n.stateRetry,
              onPressed: () => context.read<CategoriesCubit>().load(),
              variant: AppStateVariant.inline,
            ),
          ],
        ),
        CategoriesLoaded(:final categories, :final favoriteKeys) =>
          categories.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionHeader(onOptionsPressed: onOptionsPressed),
                    const AppGap(AppSpacing.s8),
                    AppStateContent(
                      icon: AppIcons.empty,
                      title: context.l10n.adhkarEmptyCategories,
                      buttonLabel: context.l10n.adhkarAddCategory,
                      onPressed: onAddCategoryTap,
                      variant: AppStateVariant.inline,
                    ),
                  ],
                )
              : _CategoriesContent(
                  categories: categories,
                  favoriteKeys: favoriteKeys,
                  onCategoryTap: onCategoryTap,
                  onCategoryLongPress: onCategoryLongPress,
                  onAddCategoryTap: onAddCategoryTap,
                  onOptionsPressed: onOptionsPressed,
                ),
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.onOptionsPressed});

  final VoidCallback onOptionsPressed;

  @override
  Widget build(BuildContext context) {
    return AppSectionHeader(
      title: context.l10n.adhkarSectionTitle,
      trailing: Semantics(
        label: context.l10n.adhkarOptions,
        button: true,
        child: AppPressable(
          onPressed: onOptionsPressed,
          child: SizedBox(
            width: AppConstants.tap48,
            height: AppConstants.tap48,
            child: Icon(
              AppIcons.more,
              size: AppSpacing.icon24,
              color: context.colors.iconBrand,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoriesContent extends StatelessWidget {
  const _CategoriesContent({
    required this.categories,
    required this.onCategoryTap,
    required this.onAddCategoryTap,
    required this.onOptionsPressed,
    this.onCategoryLongPress,
    this.favoriteKeys = const [],
    this.isSkeleton = false,
  });

  final List<AzkarCategory> categories;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory>? onCategoryLongPress;
  final VoidCallback onAddCategoryTap;
  final VoidCallback onOptionsPressed;
  final List<String> favoriteKeys;
  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final pinned = favoriteKeys.toSet();
    final card = AppCard(
      // The grid draws its own separators; the card adds its frame
      // padding around it, outside the scroll area so the top and
      // bottom insets never get clipped while the grid scrolls.
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s6,
        AppSpacing.s8,
        AppSpacing.s6,
        AppSpacing.s8,
      ),
      child: AdhkarHomeGrid(
        categories: orderCategoriesByFavorites(categories, pinned),
        favoriteKeys: pinned,
        onCategoryTap: onCategoryTap,
        onCategoryLongPress: onCategoryLongPress,
        onAddCategoryTap: onAddCategoryTap,
        isSkeleton: isSkeleton,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SectionHeader(onOptionsPressed: onOptionsPressed),
        const AppGap(AppSpacing.s8),
        // The header stays put; only the data-bound card waits out the
        // short-load window so a fast load never flashes bones.
        AppDelayedSkeleton(loading: isSkeleton, skeleton: card, child: card),
      ],
    );
  }
}
