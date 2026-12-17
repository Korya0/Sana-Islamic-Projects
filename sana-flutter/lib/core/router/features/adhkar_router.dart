import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';

/// Adhkar route fragments and the home section composition, so the rest of
/// the app touches adhkar through this one file.
abstract final class AdhkarRoutes {
  static const String readerName = 'adhkarReader';
  static const String readerPath = '/reader/:categoryKey';

  static String reader(String categoryKey) => '/reader/$categoryKey';
}

List<RouteBase> adhkarRouteList() => [
  GoRoute(
    name: AdhkarRoutes.readerName,
    path: AdhkarRoutes.readerPath,
    builder: (context, state) {
      final categoryKey = state.pathParameters['categoryKey']!;
      return BlocProvider<ReaderCubit>(
        create: (_) => getIt<ReaderCubit>()..load(categoryKey),
        child: AdhkarReaderView(categoryKey: categoryKey),
      );
    },
  ),
];

/// The adhkar section for the main home, wired to the reader and the shared
/// reading settings (the add-category flow arrives with the custom phase).
Widget buildAdhkarHomeSection(BuildContext context) => AdhkarHomeSection(
  onCategoryTap: (category) => context.push(AdhkarRoutes.reader(category.key)),
  onAddCategoryTap: () {},
  onOptionsPressed: () => unawaited(_showReadingSettings(context)),
);

Future<void> _showReadingSettings(BuildContext context) async {
  final cubit = context.read<ReadingSettingsCubit>();
  // Re-read before showing: the reader may have saved changes since this
  // route's cubit was created (spec Part 5: latest saved state on return).
  await cubit.load();
  if (!context.mounted) return;
  final state = cubit.state;
  if (state is! ReadingSettingsLoaded) return;
  await AppBottomSheet.show<void>(
    context,
    title: context.l10n.adhkarSettingsTitle,
    closeTooltip: context.l10n.adhkarBack,
    body: AdhkarSettingsSheet(
      settings: state.settings,
      onChanged: (settings) => _saveReadingSettings(context, cubit, settings),
    ),
  );
}

Future<bool> _saveReadingSettings(
  BuildContext context,
  ReadingSettingsCubit cubit,
  ReadingSettings settings,
) async {
  final result = await cubit.update(settings);
  if (result is FailureResult<void>) {
    if (context.mounted) {
      AppToast.show(
        context,
        result.failure.message(context.l10n),
        type: AppToastType.error,
      );
    }
    return false;
  }
  return true;
}
