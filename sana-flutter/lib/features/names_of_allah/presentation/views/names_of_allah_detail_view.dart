import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/text/arabic_text.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/app_prev_next_bar.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_hero_card.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_related_names.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sections.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_skeleton.dart';

class NamesOfAllahDetailView extends StatefulWidget {
  const NamesOfAllahDetailView({this.initialId, this.onIdChanged, super.key});

  final int? initialId;

  /// Called whenever the shown name changes, so the route can follow it.
  final ValueChanged<int>? onIdChanged;

  @override
  State<NamesOfAllahDetailView> createState() => _NamesOfAllahDetailViewState();
}

class _NamesOfAllahDetailViewState extends State<NamesOfAllahDetailView> {
  final ScrollController _scrollController = ScrollController();

  late int? _currentId = widget.initialId;

  @override
  void didUpdateWidget(covariant NamesOfAllahDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new id from the route (deep link) restarts the shown name; the id we
    // just reported ourselves arrives back equal to [_currentId] and keeps it.
    if (oldWidget.initialId != widget.initialId &&
        widget.initialId != _currentId) {
      _currentId = widget.initialId;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectId(int id) {
    if (id == _currentId) return;
    setState(() => _currentId = id);
    widget.onIdChanged?.call(id);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(AppConstants.p0);
    }
  }

  /// Leaves the detail screen; next/previous are the only in-screen moves.
  void _handleBack() => context.popOrHome();

  NameOfAllahModel? _findByName(
    List<NameOfAllahModel> allNames,
    String targetName,
  ) {
    for (final candidate in allNames) {
      if (candidate.name == targetName || candidate.nameArabic == targetName) {
        return candidate;
      }
    }

    final canonicalTarget = ArabicText.normalizeForNameMatching(targetName);
    if (canonicalTarget.isEmpty) return null;

    NameOfAllahModel? match;
    for (final candidate in allNames) {
      if (ArabicText.normalizeForNameMatching(candidate.name) ==
              canonicalTarget ||
          ArabicText.normalizeForNameMatching(candidate.nameArabic) ==
              canonicalTarget) {
        if (match != null && match.id != candidate.id) return null;
        match = candidate;
      }
    }
    return match;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NamesOfAllahCubit>();

    return BlocBuilder<NamesOfAllahCubit, NamesOfAllahState>(
      builder: (context, state) {
        final (title, body) = switch (state) {
          NamesOfAllahInitial() || NamesOfAllahLoading() => (
            l10n.namesOfAllahTitle,
            CustomScrollView(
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
                        AppPrevNextBar(
                          center: const SizedBox.shrink(),
                          onPrevious: null,
                          onNext: null,
                          previousLabel: l10n.adhkarPrevious,
                          nextLabel: l10n.adhkarNext,
                        ),
                        const AppGap(AppSpacing.s12),
                        const NameDetailSkeleton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          NamesOfAllahError() => (
            l10n.namesOfAllahTitle,
            _DetailStateBody(
              child: Center(
                child: AppStateContent.error(
                  context,
                  title: l10n.namesOfAllahLoadError,
                  retryLabel: l10n.namesOfAllahRetry,
                  onRetry: cubit.load,
                ),
              ),
            ),
          ),
          NamesOfAllahLoaded(:final allNames) => _buildLoaded(
            context,
            allNames,
          ),
        };
        return Scaffold(
          appBar: AppTopBar(title: title, onBackPressed: _handleBack),
          body: body,
        );
      },
    );
  }

  (String, Widget) _buildLoaded(
    BuildContext context,
    List<NameOfAllahModel> allNames,
  ) {
    final l10n = context.l10n;
    final currentIndex = allNames.indexWhere((e) => e.id == _currentId);
    if (currentIndex < 0) {
      return (
        l10n.namesOfAllahTitle,
        _DetailStateBody(
          child: Center(
            child: AppStateContent(
              icon: AppIcons.error,
              iconColor: context.colors.errorText,
              title: l10n.namesOfAllahNotFound,
              buttonLabel: l10n.back,
              onPressed: _handleBack,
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

    final relatedTargets = <NameOfAllahModel>[
      for (final related in item.relatedNames) ?_findByName(allNames, related),
    ];

    final sections = <Widget>[
      if (item.explanation.isNotEmpty)
        NameDetailTextSection(
          title: l10n.namesOfAllahExplanationLabel,
          body: item.explanation,
        ),
      if (item.quranEvidence.isNotEmpty)
        NameDetailEvidenceSection(
          title: l10n.namesOfAllahQuranEvidenceLabel,
          evidences: item.quranEvidence,
          isQuran: true,
        ),
      if (item.hadithEvidence.isNotEmpty)
        NameDetailEvidenceSection(
          title: l10n.namesOfAllahHadithEvidenceLabel,
          evidences: item.hadithEvidence,
          isQuran: false,
        ),
      if (item.scholarlyStatements.isNotEmpty)
        NameDetailScholarlySection(
          title: l10n.namesOfAllahScholarlyStatementsLabel,
          statements: item.scholarlyStatements,
        ),
      if (relatedTargets.isNotEmpty)
        NameDetailRelatedNames(
          title: l10n.namesOfAllahRelatedNamesLabel,
          targets: relatedTargets,
          onTap: (target) => _selectId(target.id),
        ),
    ];

    return (
      item.nameArabic,
      CustomScrollView(
        controller: _scrollController,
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
                  AppPrevNextBar(
                    center: const SizedBox.shrink(),
                    onPrevious: prevItem == null
                        ? null
                        : () => _selectId(prevItem.id),
                    onNext: nextItem == null
                        ? null
                        : () => _selectId(nextItem.id),
                    previousLabel: prevItem?.nameArabic,
                    nextLabel: nextItem?.nameArabic,
                    previousKey: const ValueKey('names_previous'),
                    nextKey: const ValueKey('names_next'),
                  ),
                  const AppGap(AppSpacing.s12),
                  AppCrossFade(
                    duration: AppDurations.ms200,
                    child: KeyedSubtree(
                      key: ValueKey(item.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NameDetailHeroCard(item: item),
                          for (final section in sections) ...[
                            const AppGap(AppSpacing.s12),
                            section,
                          ],
                        ],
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

/// Shared body for the detail screen's error and not-found states:
/// padded content that fills the remaining viewport beneath [AppTopBar].
class _DetailStateBody extends StatelessWidget {
  const _DetailStateBody({required this.child});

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
