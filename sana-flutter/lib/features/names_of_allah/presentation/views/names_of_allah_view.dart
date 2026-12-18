import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/router/features/names_of_allah_router.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_header.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(NamesOfAllahCubit cubit) {
    _searchController.clear();
    cubit.clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NamesOfAllahCubit>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s8,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTopBar(title: l10n.namesOfAllahTitle),
            const AppGap(AppSpacing.s12),
            AppTextField(
              controller: _searchController,
              hintText: l10n.namesOfAllahSearchHint,
              prefixIcon: AppIcons.search,
              inputFormatters: AppInputFormatters.arabicText(
                maxLength: AppConstants.namesSearchMaxLength,
              ),
              onChanged: cubit.search,
            ),
            const AppGap(AppSpacing.s12),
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
                        child: AppStateContent(
                          icon: AppIcons.error,
                          iconColor: context.colors.errorText,
                          title: l10n.namesOfAllahLoadError,
                          buttonLabel: l10n.namesOfAllahRetry,
                          onPressed: cubit.load,
                        ),
                      ),
                      NamesOfAllahLoaded(:final filteredNames) =>
                        filteredNames.isEmpty
                            ? Center(
                                child: AppStateContent(
                                  icon: AppIcons.search,
                                  title: l10n.namesOfAllahSearchEmpty,
                                  buttonLabel: l10n.namesOfAllahClearSearch,
                                  onPressed: () => _clearSearch(cubit),
                                ),
                              )
                            : NamesOfAllahGrid(
                                names: filteredNames,
                                onNameTap: (item) => unawaited(
                                  context.pushNamed(
                                    NamesOfAllahRoutes.namesOfAllahDetailName,
                                    pathParameters: {
                                      NamesOfAllahRoutes.idParam: '${item.id}',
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
    );
  }
}
