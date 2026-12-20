import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/features/names_of_allah_router.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/names_of_allah_grid.dart';

enum _NamesContentState { loading, empty, loaded, error }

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

  Widget _topBar(BuildContext context, NamesOfAllahCubit cubit) {
    final l10n = context.l10n;
    return AppTopBar(
      title: l10n.namesOfAllahTitle,
      // While searching, back leaves the search instead of the screen.
      onBackPressed: _isSearching ? () => _stopSearch(cubit) : null,
      titleWidget: _isSearching
          ? AppTextField(
              controller: _searchController,
              hintText: l10n.namesOfAllahSearchHint,
              prefixIcon: AppIcons.search,
              autofocus: true,
              inputFormatters: AppInputFormatters.arabicText(
                maxLength: AppConstants.namesSearchMaxLength,
              ),
              onChanged: cubit.search,
            )
          : null,
      trailing: AppIconButton(
        icon: _isSearching ? AppIcons.close : AppIcons.search,
        semanticLabel: _isSearching
            ? l10n.namesOfAllahClearSearch
            : l10n.namesOfAllahSearchHint,
        onPressed: _isSearching
            ? () => _stopSearch(cubit)
            : () => setState(() => _isSearching = true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NamesOfAllahCubit>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _topBar(context, cubit),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s16,
                AppSpacing.s12,
                AppSpacing.s16,
                context.screenBottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BlocBuilder<NamesOfAllahCubit, NamesOfAllahState>(
                      builder: (context, state) => AppCrossFade(
                        duration: AppDurations.ms200,
                        child: KeyedSubtree(
                          key: ValueKey(switch (state) {
                            NamesOfAllahInitial() ||
                            NamesOfAllahLoading() => _NamesContentState.loading,
                            NamesOfAllahLoaded(:final filteredNames) =>
                              filteredNames.isEmpty
                                  ? _NamesContentState.empty
                                  : _NamesContentState.loaded,
                            NamesOfAllahError() => _NamesContentState.error,
                          }),
                          child: switch (state) {
                            NamesOfAllahInitial() ||
                            NamesOfAllahLoading() => NamesOfAllahGrid(
                              names: const [],
                              isSkeleton: true,
                              onNameTap: (_) {},
                            ),
                            NamesOfAllahError() => Center(
                              child: AppStateContent.error(
                                context,
                                title: l10n.namesOfAllahLoadError,
                                retryLabel: l10n.namesOfAllahRetry,
                                onRetry: cubit.load,
                              ),
                            ),
                            NamesOfAllahLoaded(:final filteredNames) =>
                              filteredNames.isEmpty
                                  ? Center(
                                      child: AppStateContent(
                                        icon: AppIcons.search,
                                        title: l10n.namesOfAllahSearchEmpty,
                                        buttonLabel:
                                            l10n.namesOfAllahClearSearch,
                                        onPressed: () => _clearSearch(cubit),
                                      ),
                                    )
                                  : NamesOfAllahGrid(
                                      names: filteredNames,
                                      onNameTap: (item) => unawaited(
                                        context.pushNamed(
                                          NamesOfAllahRoutes
                                              .namesOfAllahDetailName,
                                          pathParameters: {
                                            NamesOfAllahRoutes.idParam:
                                                '${item.id}',
                                          },
                                        ),
                                      ),
                                    ),
                          },
                        ),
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
