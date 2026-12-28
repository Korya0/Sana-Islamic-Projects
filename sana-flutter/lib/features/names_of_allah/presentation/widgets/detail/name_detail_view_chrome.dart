import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/utils/name_detail_related_resolver.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_loaded_content.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_skeleton.dart';

/// Composes the routed detail scaffold and all data-dependent states.
class NameDetailViewChrome extends StatelessWidget {
  const NameDetailViewChrome({
    required this.state,
    required this.currentId,
    required this.scrollController,
    required this.onBack,
    required this.onSelectId,
    required this.onRetry,
    super.key,
  });

  final NamesOfAllahState state;
  final int? currentId;
  final ScrollController scrollController;
  final VoidCallback onBack;
  final ValueChanged<int> onSelectId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (state) {
      NamesOfAllahInitial() || NamesOfAllahLoading() => Scaffold(
        appBar: AppTopBar(title: l10n.namesOfAllahTitle, onBackPressed: onBack),
        body: const _NameDetailLoadingBody(),
      ),
      NamesOfAllahError() => Scaffold(
        appBar: AppTopBar(title: l10n.namesOfAllahTitle, onBackPressed: onBack),
        body: _NameDetailStateBody(
          child: Center(
            child: AppStateContent.error(
              context,
              title: l10n.namesOfAllahLoadError,
              retryLabel: l10n.namesOfAllahRetry,
              onRetry: onRetry,
            ),
          ),
        ),
      ),
      NamesOfAllahLoaded(:final allNames) => _NameDetailLoadedChrome(
        allNames: allNames,
        currentId: currentId,
        scrollController: scrollController,
        onBack: onBack,
        onSelectId: onSelectId,
      ),
    };
  }
}

class _NameDetailLoadingBody extends StatelessWidget {
  const _NameDetailLoadingBody();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.s16,
            AppSpacing.s12,
            AppSpacing.s16,
            context.screenBottom,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [const NameDetailSkeleton()],
            ),
          ),
        ),
      ],
    );
  }
}

class _NameDetailStateBody extends StatelessWidget {
  const _NameDetailStateBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              context.screenBottom,
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _NameDetailLoadedChrome extends StatelessWidget {
  const _NameDetailLoadedChrome({
    required this.allNames,
    required this.currentId,
    required this.scrollController,
    required this.onBack,
    required this.onSelectId,
  });

  final List<NameOfAllahModel> allNames;
  final int? currentId;
  final ScrollController scrollController;
  final VoidCallback onBack;
  final ValueChanged<int> onSelectId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentIndex = allNames.indexWhere((item) => item.id == currentId);
    if (currentIndex < 0) {
      return Scaffold(
        appBar: AppTopBar(title: l10n.namesOfAllahTitle, onBackPressed: onBack),
        body: _NameDetailStateBody(
          child: Center(
            child: AppStateContent(
              icon: AppIcons.error,
              iconColor: context.colors.errorText,
              title: l10n.namesOfAllahNotFound,
              buttonLabel: l10n.back,
              onPressed: onBack,
            ),
          ),
        ),
      );
    }

    final item = allNames[currentIndex];
    final prevItem = currentIndex > 0 ? allNames[currentIndex - 1] : null;
    final nextItem = currentIndex < allNames.length - 1
        ? allNames[currentIndex + 1]
        : null;
    final relatedTargets = NameDetailRelatedResolver.resolve(
      allNames,
      item.relatedNames,
    );

    return Scaffold(
      appBar: AppTopBar(title: item.nameArabic, onBackPressed: onBack),
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverPadding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s16,
              AppSpacing.s12,
              AppSpacing.s16,
              context.screenBottom,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCrossFade(
                    duration: AppDurations.ms200,
                    child: KeyedSubtree(
                      key: ValueKey(item.id),
                      child: NameDetailLoadedContent(
                        item: item,
                        relatedTargets: relatedTargets,
                        onSelectId: onSelectId,
                        onPrevious: prevItem == null
                            ? null
                            : () => onSelectId(prevItem.id),
                        onNext: nextItem == null
                            ? null
                            : () => onSelectId(nextItem.id),
                        previousLabel: prevItem?.nameArabic,
                        nextLabel: nextItem?.nameArabic,
                      ),
                    ),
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
