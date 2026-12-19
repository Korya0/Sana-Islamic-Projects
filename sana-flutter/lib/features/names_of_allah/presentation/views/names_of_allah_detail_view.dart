import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_bottom_nav_bar.dart';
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

  /// Previously viewed ids, so Back walks the visited names before leaving.
  final List<int> _history = [];

  late int? _currentId = widget.initialId;

  @override
  void didUpdateWidget(covariant NamesOfAllahDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new id from the route (deep link) restarts the walk; the id we just
    // reported ourselves arrives back equal to [_currentId] and keeps it.
    if (oldWidget.initialId != widget.initialId &&
        widget.initialId != _currentId) {
      _currentId = widget.initialId;
      _history.clear();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectId(int id) {
    if (id == _currentId) return;
    setState(() {
      final current = _currentId;
      if (current != null) _history.add(current);
      _currentId = id;
    });
    widget.onIdChanged?.call(id);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(AppConstants.p0);
    }
  }

  void _handleBack() {
    if (_history.isNotEmpty) {
      final previous = _history.removeLast();
      setState(() => _currentId = previous);
      widget.onIdChanged?.call(previous);
      return;
    }
    // Opened directly (no route beneath): fall back to Home.
    context.popOrHome();
  }

  NameOfAllahModel? _findByName(
    List<NameOfAllahModel> allNames,
    String targetName,
  ) {
    for (final candidate in allNames) {
      if (candidate.name == targetName || candidate.nameArabic == targetName) {
        return candidate;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NamesOfAllahCubit>();

    return PopScope(
      canPop: _history.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: BlocBuilder<NamesOfAllahCubit, NamesOfAllahState>(
          builder: (context, state) => switch (state) {
            NamesOfAllahInitial() || NamesOfAllahLoading() => CustomScrollView(
              slivers: [
                AppSliverAppBar(
                  title: l10n.namesOfAllahTitle,
                  onBackPressed: _handleBack,
                ),
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.s16,
                    AppSpacing.s12,
                    AppSpacing.s16,
                    context.screenBottom,
                  ),
                  sliver: const SliverToBoxAdapter(
                    child: AppSkeleton(child: NameDetailSkeleton()),
                  ),
                ),
              ],
            ),
            NamesOfAllahError() => CustomScrollView(
              slivers: [
                AppSliverAppBar(
                  title: l10n.namesOfAllahTitle,
                  onBackPressed: _handleBack,
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      context.screenBottom,
                    ),
                    child: Center(
                      child: AppStateContent(
                        icon: AppIcons.error,
                        iconColor: context.colors.errorText,
                        title: l10n.namesOfAllahLoadError,
                        buttonLabel: l10n.namesOfAllahRetry,
                        onPressed: cubit.load,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            NamesOfAllahLoaded(:final allNames) => _buildLoaded(
              context,
              allNames,
            ),
          },
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, List<NameOfAllahModel> allNames) {
    final l10n = context.l10n;
    final currentIndex = allNames.indexWhere((e) => e.id == _currentId);
    if (currentIndex < 0) {
      return CustomScrollView(
        slivers: [
          AppSliverAppBar(
            title: l10n.namesOfAllahTitle,
            onBackPressed: _handleBack,
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                context.screenBottom,
              ),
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
          ),
        ],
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

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              AppSliverAppBar(
                title: item.nameArabic,
                onBackPressed: _handleBack,
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.s16,
                  AppSpacing.s12,
                  AppSpacing.s16,
                  AppSpacing.s16,
                ),
                sliver: SliverToBoxAdapter(
                  child: AppCrossFade(
                    duration: AppDurations.ms200,
                    child: KeyedSubtree(
                      key: ValueKey(item.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NameDetailHeroCard(item: item),
                          if (item.explanation.isNotEmpty) ...[
                            const AppGap(AppSpacing.s12),
                            NameDetailTextSection(
                              title: l10n.namesOfAllahExplanationLabel,
                              body: item.explanation,
                            ),
                          ],
                          if (item.quranEvidence.isNotEmpty) ...[
                            const AppGap(AppSpacing.s12),
                            NameDetailEvidenceSection(
                              title: l10n.namesOfAllahQuranEvidenceLabel,
                              evidences: item.quranEvidence,
                              isQuran: true,
                            ),
                          ],
                          if (item.hadithEvidence.isNotEmpty) ...[
                            const AppGap(AppSpacing.s12),
                            NameDetailEvidenceSection(
                              title: l10n.namesOfAllahHadithEvidenceLabel,
                              evidences: item.hadithEvidence,
                              isQuran: false,
                            ),
                          ],
                          if (item.scholarlyStatements.isNotEmpty) ...[
                            const AppGap(AppSpacing.s12),
                            NameDetailScholarlySection(
                              title: l10n.namesOfAllahScholarlyStatementsLabel,
                              statements: item.scholarlyStatements,
                            ),
                          ],
                          if (relatedTargets.isNotEmpty) ...[
                            const AppGap(AppSpacing.s12),
                            NameDetailRelatedNames(
                              title: l10n.namesOfAllahRelatedNamesLabel,
                              targets: relatedTargets,
                              onTap: (target) => _selectId(target.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        NameDetailBottomNavBar(
          onPrevious: prevItem == null ? null : () => _selectId(prevItem.id),
          onNext: nextItem == null ? null : () => _selectId(nextItem.id),
        ),
      ],
    );
  }
}
