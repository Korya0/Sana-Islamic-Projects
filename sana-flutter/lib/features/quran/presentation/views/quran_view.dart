import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_circle_progress.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/quran/data/constants/quran_share_keys.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/reader/quran_library_reader.dart';

/// Entry screen for the Quran reader feature.
///
/// Shows [AppCircleProgress] during initialization, an inline retryable error
/// state on failure, and delegates the reader surface to [QuranLibraryReader].
class QuranView extends StatelessWidget {
  const QuranView({
    super.key,
    required this.microphonePermissionService,
    this.initialShortcut,
  });

  final MicrophonePermissionService microphonePermissionService;
  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) => BlocProvider<QuranCubit>(
    create: (_) {
      final cubit = getIt<QuranCubit>();
      unawaited(cubit.initialize());
      return cubit;
    },
    child: _QuranViewContent(
      microphonePermissionService: microphonePermissionService,
      initialShortcut: initialShortcut,
    ),
  );
}

class _QuranViewContent extends StatelessWidget {
  const _QuranViewContent({
    required this.microphonePermissionService,
    required this.initialShortcut,
  });

  final MicrophonePermissionService microphonePermissionService;
  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) {
    final isDark = context.brightness == Brightness.dark;
    final readerBackground = isDark
        ? QuranShareKeys.darkBackground
        : QuranShareKeys.lightBackground;

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) => switch (state) {
        QuranInitial() || QuranLoading() => Scaffold(
          backgroundColor: readerBackground,
          body: const Center(child: AppCircleProgress()),
        ),
        QuranReady() => QuranLibraryReader(
          microphonePermissionService: microphonePermissionService,
          initialShortcut: initialShortcut,
        ),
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
}
