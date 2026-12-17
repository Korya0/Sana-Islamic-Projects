import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_form_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_sheet.dart';

/// Adhkar route fragments and the home section compositions, so the rest of
/// the app touches adhkar through this one file.
abstract final class AdhkarRoutes {
  static const String readerName = 'adhkarReader';
  static const String readerPath = '/reader/:categoryKey';
  static const String tasbeehName = 'tasbeeh';
  static const String tasbeehPath = '/tasbeeh';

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
  GoRoute(
    name: AdhkarRoutes.tasbeehName,
    path: AdhkarRoutes.tasbeehPath,
    builder: (context, state) => BlocProvider<TasbeehCubit>(
      create: (_) => getIt<TasbeehCubit>()..load(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<TasbeehCubit>();
          return TasbeehView(
            onListPressed: () => unawaited(_showTasbeehItems(context, cubit)),
            onCreatePressed: () => unawaited(_showTasbeehForm(context, cubit)),
            onEditPressed: (item) =>
                unawaited(_showTasbeehForm(context, cubit, item: item)),
            onDeletePressed: (item) =>
                unawaited(_confirmDeleteTasbeeh(context, cubit, item)),
          );
        },
      ),
    ),
  ),
];

/// The tasbeeh card above the adhkar section on the main home.
Widget buildTasbeehHomeSection(BuildContext context) {
  final cubit = context.read<TasbeehCubit>();
  return TasbeehHomeSection(
    onPresetSelected: (text) =>
        unawaited(_addPresetAndOpen(context, cubit, text)),
    onCreatePressed: () => unawaited(_showTasbeehForm(context, cubit)),
    onContinuePressed: () => unawaited(_openTasbeeh(context, cubit)),
  );
}

/// Opens the tasbeeh screen, then re-reads the saved state on return (spec
/// Part 5: a screen shows the latest saved state).
Future<void> _openTasbeeh(BuildContext context, TasbeehCubit cubit) async {
  await context.push(AdhkarRoutes.tasbeehPath);
  if (!cubit.isClosed) await cubit.load();
}

/// Saves a home preset (reporting a persistence failure instead of opening
/// an empty screen), then opens the tasbeeh screen on success.
Future<void> _addPresetAndOpen(
  BuildContext context,
  TasbeehCubit cubit,
  String text,
) async {
  final result = await cubit.addPreset(text);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    AppToast.show(
      context,
      result.failure.message(context.l10n),
      type: AppToastType.error,
    );
    return;
  }
  await _openTasbeeh(context, cubit);
}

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

Future<void> _showTasbeehItems(BuildContext context, TasbeehCubit cubit) async {
  await cubit.pushVolumeCover();
  try {
    if (!context.mounted) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.tasbeehList,
      closeTooltip: context.l10n.adhkarBack,
      body: BlocProvider<TasbeehCubit>.value(
        value: cubit,
        child: BlocBuilder<TasbeehCubit, TasbeehState>(
          builder: (sheetContext, state) {
            if (state is! TasbeehLoaded) return const SizedBox.shrink();
            return TasbeehItemsSheet(
              items: state.items,
              selectedId: state.selectedId,
              onSelect: (item) =>
                  unawaited(_selectItem(sheetContext, cubit, item)),
              onEdit: (item) {
                sheetContext.pop();
                unawaited(_showTasbeehForm(context, cubit, item: item));
              },
              onDelete: (item) =>
                  unawaited(_confirmDeleteTasbeeh(sheetContext, cubit, item)),
            );
          },
        ),
      ),
    );
  } finally {
    if (!cubit.isClosed) await cubit.popVolumeCover();
  }
}

Future<void> _selectItem(
  BuildContext context,
  TasbeehCubit cubit,
  TasbeehItem item,
) async {
  final result = await cubit.select(item.id);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    AppToast.show(
      context,
      result.failure.message(context.l10n),
      type: AppToastType.error,
    );
    return;
  }
  context.pop();
}

Future<void> _showTasbeehForm(
  BuildContext context,
  TasbeehCubit cubit, {
  TasbeehItem? item,
}) async {
  final state = cubit.state;
  final existingTexts = state is TasbeehLoaded
      ? [
          for (final each in state.items)
            if (each.id != item?.id) each.text,
        ]
      : const <String>[];
  await cubit.pushVolumeCover();
  try {
    if (!context.mounted) return;
    await TasbeehFormSheet.show(
      context,
      title: item == null
          ? context.l10n.tasbeehCreate
          : context.l10n.tasbeehEdit,
      initialText: item?.text ?? '',
      initialTarget: item?.targetCount,
      existingTexts: existingTexts,
      onSubmit: (text, target) async {
        final result = item == null
            ? await cubit.addItem(text, targetCount: target)
            : await cubit.editItem(
                item.id,
                text: text,
                targetCount: () => target,
              );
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
      },
    );
  } finally {
    if (!cubit.isClosed) await cubit.popVolumeCover();
  }
}

Future<void> _confirmDeleteTasbeeh(
  BuildContext context,
  TasbeehCubit cubit,
  TasbeehItem item,
) async {
  await cubit.pushVolumeCover();
  try {
    if (!context.mounted) return;
    final confirmed = await AppDialog.show(
      context,
      title: context.l10n.tasbeehDeleteTitle,
      content: Text(
        context.l10n.tasbeehDeleteMessage,
        style: AppTextStyles.font14W500Secondary(context),
      ),
      outlineLabel: context.l10n.tasbeehCancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: context.l10n.tasbeehDelete,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.tasbeehCancel,
    );
    if ((confirmed ?? false) && !cubit.isClosed) {
      final result = await cubit.deleteItem(item.id);
      if (result is FailureResult<void> && context.mounted) {
        AppToast.show(
          context,
          result.failure.message(context.l10n),
          type: AppToastType.error,
        );
      }
    }
  } finally {
    if (!cubit.isClosed) await cubit.popVolumeCover();
  }
}
