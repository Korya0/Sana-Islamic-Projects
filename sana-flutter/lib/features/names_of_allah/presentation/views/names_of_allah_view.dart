import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/widgets/app_search_top_bar.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_sheet.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_grid.dart';

class NamesOfAllahView extends StatefulWidget {
  const NamesOfAllahView({super.key});

  @override
  State<NamesOfAllahView> createState() => _NamesOfAllahViewState();
}

class _NamesOfAllahViewState extends State<NamesOfAllahView> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(NamesOfAllahCubit cubit) {
    _searchController.clear();
    cubit.clearSearch();
  }

  /// Leaves search (back or the close icon): clears the query so the grid
  /// returns to every name, and never pops the screen.
  void _stopSearch(NamesOfAllahCubit cubit) {
    _clearSearch(cubit);
    setState(() => _isSearching = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NamesOfAllahCubit>();
    final screenPadding = EdgeInsetsDirectional.fromSTEB(
      AppSpacing.s16,
      AppSpacing.s12,
      AppSpacing.s16,
      context.screenBottom,
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppSearchTopBar(
        title: l10n.namesOfAllahTitle,
        searchHintText: l10n.namesOfAllahSearchHint,
        searchLabel: l10n.namesOfAllahSearchHint,
        clearSearchLabel: l10n.namesOfAllahClearSearch,
        controller: _searchController,
        isSearching: _isSearching,
        onSearchChanged: cubit.search,
        onStopSearch: () => _stopSearch(cubit),
        onStartSearch: () => setState(() => _isSearching = true),
        inputFormatters: AppInputFormatters.arabicText(
          maxLength: AppConstants.namesSearchMaxLength,
        ),
      ),
      body: BlocBuilder<NamesOfAllahCubit, NamesOfAllahState>(
        builder: (context, state) => switch (state) {
          NamesOfAllahInitial() || NamesOfAllahLoading() => AppDelayedSkeleton(
            loading: true,
            skeleton: NamesOfAllahGrid(
              names: const [],
              isSkeleton: true,
              padding: screenPadding,
              onNameTap: (_) {},
            ),
            child: const SizedBox.shrink(),
          ),
          NamesOfAllahError(:final failure) => AppStateContent.error(
            context,
            message: failure.message(l10n),
            onRetry: cubit.load,
          ),
          NamesOfAllahLoaded(:final allNames, :final filteredNames) =>
            filteredNames.isEmpty
                ? AppStateContent(
                    icon: AppIcons.search,
                    title: l10n.namesOfAllahSearchEmpty,
                    buttonLabel: l10n.namesOfAllahClearSearch,
                    onPressed: () => _clearSearch(cubit),
                  )
                : NamesOfAllahGrid(
                    names: filteredNames,
                    padding: screenPadding,
                    onNameTap: (item) => unawaited(
                      NameDetailSheet.show(
                        context,
                        item: item,
                        allNames: allNames,
                      ),
                    ),
                  ),
        },
      ),
    );
  }
}
