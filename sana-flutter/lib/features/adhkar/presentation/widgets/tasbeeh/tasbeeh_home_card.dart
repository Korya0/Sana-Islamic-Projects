import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/widgets/app_card.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_initial_card.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_saved_card.dart';

/// Tasbeeh card for the main home (spec Part 2): the shared initial card
/// when nothing is saved, the saved gauge card otherwise, and a boned card
/// while loading (never a flash of the empty presets).
class TasbeehHomeCard extends StatelessWidget {
  const TasbeehHomeCard({
    required this.onPresetSelected,
    required this.onCreatePressed,
    required this.onContinuePressed,
    super.key,
  });

  final ValueChanged<String> onPresetSelected;
  final VoidCallback onCreatePressed;
  final VoidCallback onContinuePressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasbeehCubit, TasbeehState>(
      buildWhen: (previous, current) => switch ((previous, current)) {
        (final TasbeehLoaded before, final TasbeehLoaded after) =>
          before.selectedId != after.selectedId ||
              !listEquals(before.items, after.items),
        _ => previous.runtimeType != current.runtimeType,
      },
      builder: (context, state) => AppCard(
        padding: const EdgeInsets.all(AppSpacing.s12),
        child: switch (state) {
          TasbeehLoading() => AppSkeleton(
            child: TasbeehInitialCard(
              onPresetSelected: (_) {},
              onCreatePressed: () {},
            ),
          ),
          TasbeehLoaded(:final selected) =>
            selected == null
                ? TasbeehInitialCard(
                    onPresetSelected: onPresetSelected,
                    onCreatePressed: onCreatePressed,
                  )
                : TasbeehSavedCard(
                    item: selected,
                    onContinuePressed: onContinuePressed,
                  ),
        },
      ),
    );
  }
}
