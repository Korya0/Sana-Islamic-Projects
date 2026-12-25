import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/reader/quran_library_reader.dart';

/// Entry screen for the Quran reader feature.
///
/// Renders no app-owned loading indicator (decision D-001), shows an inline
/// retryable error state on initialization failure, and delegates the reader
/// surface to [QuranLibraryReader].
class QuranView extends StatelessWidget {
  const QuranView({super.key, this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) => BlocProvider<QuranCubit>(
    create: (_) {
      final cubit = getIt<QuranCubit>();
      unawaited(cubit.initialize());
      return cubit;
    },
    child: _QuranViewContent(initialShortcut: initialShortcut),
  );
}

class _QuranViewContent extends StatelessWidget {
  const _QuranViewContent({required this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) => BlocBuilder<QuranCubit, QuranState>(
    builder: (context, state) => switch (state) {
      QuranInitial() || QuranLoading() => const Scaffold(
        body: Center(child: AppCircleProgress()),
      ),
      QuranReady() => QuranLibraryReader(initialShortcut: initialShortcut),
      QuranFailed(:final failure) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: AppStateContent.error(
                  context,
                  message: failure.message(context.l10n),
                  onRetry: () => context.read<QuranCubit>().retry(),
                ),
              ),
            ),
          ],
        ),
      ),
    },
  );
}
