import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_menu_tile.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_shortcuts.dart';

/// Lazy-loaded حصن المسلم bottom sheet body.
class AdhkarHisnSheetBody extends StatelessWidget {
  const AdhkarHisnSheetBody({
    required this.onCategoryTap,
    required this.onCategoryPinPressed,
    required this.onRetry,
    super.key,
  });

  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory> onCategoryPinPressed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is! CategoriesLoaded || !state.groupsLoaded) {
          return const _SheetLoadingSkeleton();
        }
        if (state.groupsFailure != null) {
          return _SheetError(failure: state.groupsFailure!, onRetry: onRetry);
        }
        if (state.groups.isEmpty) {
          return AppStateContent(
            icon: AppIcons.empty,
            title: context.l10n.adhkarEmptyItems,
            variant: AppStateVariant.inline,
          );
        }
        return AppMenuList(
          children: [
            for (final group in state.groups)
              ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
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
                        for (final category in state.categories.where(
                          (c) =>
                              c.groupId == group.id &&
                              c.kind == AzkarCategoryKind.builtIn,
                        ))
                          _PinnableTile(
                            title: category.title,
                            isPinned: state.favoriteKeys.contains(category.key),
                            hidePin: adhkarDefaultShortcutKeys.contains(
                              category.key,
                            ),
                            onTap: () => onCategoryTap(category),
                            onPinPressed: () => onCategoryPinPressed(category),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/// Lazy-loaded shelf sheet body (الرقية الشرعية / أدعية جامعة / أدعية الأهل).
class AdhkarShelfSheetBody extends StatelessWidget {
  const AdhkarShelfSheetBody({
    required this.shelfId,
    required this.onCategoryTap,
    required this.onCategoryPinPressed,
    required this.onRetry,
    super.key,
  });

  final String shelfId;
  final ValueChanged<AzkarCategory> onCategoryTap;
  final ValueChanged<AzkarCategory> onCategoryPinPressed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is! CategoriesLoaded || !state.shelvesLoaded) {
          return const _SheetLoadingSkeleton();
        }
        if (state.shelvesFailure != null) {
          return _SheetError(failure: state.shelvesFailure!, onRetry: onRetry);
        }
        final shelf = state.shelfById(shelfId);
        if (shelf == null || shelf.categories.isEmpty) {
          return AppStateContent(
            icon: AppIcons.empty,
            title: context.l10n.adhkarEmptyItems,
            variant: AppStateVariant.inline,
          );
        }
        return AppMenuList(
          children: [
            for (final category in shelf.categories)
              _PinnableTile(
                title: category.title,
                isPinned: state.favoriteKeys.contains(category.key),
                onTap: () => onCategoryTap(category),
                onPinPressed: () => onCategoryPinPressed(category),
              ),
          ],
        );
      },
    );
  }
}

/// Lazy-loaded Quran duas sheet body.
class AdhkarQuranSheetBody extends StatelessWidget {
  const AdhkarQuranSheetBody({
    required this.onSurahTap,
    required this.onSurahPinPressed,
    required this.onRetry,
    super.key,
  });

  final ValueChanged<AzkarSurah> onSurahTap;
  final ValueChanged<AzkarSurah> onSurahPinPressed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is! CategoriesLoaded || !state.surahsLoaded) {
          return const _SheetLoadingSkeleton();
        }
        if (state.surahsFailure != null) {
          return _SheetError(failure: state.surahsFailure!, onRetry: onRetry);
        }
        if (state.surahs.isEmpty) {
          return AppStateContent(
            icon: AppIcons.empty,
            title: context.l10n.adhkarEmptyItems,
            variant: AppStateVariant.inline,
          );
        }
        return AppMenuList(
          children: [
            for (final surah in state.surahs)
              _PinnableTile(
                title: surah.title,
                isPinned: state.favoriteKeys.contains(surah.key),
                onTap: () => onSurahTap(surah),
                onPinPressed: () => onSurahPinPressed(surah),
              ),
          ],
        );
      },
    );
  }
}

class _PinnableTile extends StatelessWidget {
  const _PinnableTile({
    required this.title,
    required this.isPinned,
    required this.onTap,
    required this.onPinPressed,
    this.hidePin = false,
  });

  final String title;
  final bool isPinned;
  final bool hidePin;
  final VoidCallback onTap;
  final VoidCallback onPinPressed;

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      title: title,
      onPressed: onTap,
      trailing: hidePin
          ? null
          : AppIconButton(
              icon: AppIcons.bookmark,
              onPressed: onPinPressed,
              color: isPinned
                  ? context.colors.iconBrand
                  : context.colors.iconSecondary,
              size: AppSpacing.icon20,
              semanticLabel: isPinned
                  ? context.l10n.adhkarFavoriteUnpin
                  : context.l10n.adhkarFavoritePin,
              tooltip: isPinned
                  ? context.l10n.adhkarFavoriteUnpin
                  : context.l10n.adhkarFavoritePin,
            ),
    );
  }
}

class _SheetLoadingSkeleton extends StatelessWidget {
  const _SheetLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final placeholder = context.l10n.adhkarSectionTitle;
    return AppSkeleton(
      child: AppMenuList(
        children: [for (var i = 0; i < 4; i++) AppListTile(title: placeholder)],
      ),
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
      padding: const EdgeInsetsDirectional.all(AppSpacing.s16),
      child: AppStateContent.error(
        context,
        message: failure.message(context.l10n),
        onRetry: () {
          context.popRoot();
          onRetry();
        },
      ),
    );
  }
}
