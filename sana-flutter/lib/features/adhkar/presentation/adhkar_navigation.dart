import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart' hide GoRouterHelper;

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';
import 'package:sana/features/adhkar/domain/services/tasbeeh_reminder_schedule.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/categories/categories_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reader/reader_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/reminder/reminder_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_category_actions_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_options_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/editor/zikr_form_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/reminder/reminder_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_form_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_options_sheet.dart';

/// Routes notification taps (and a cold-start launch) to the reader of the
/// category in the payload (spec Part 4). Lives as long as the app.
Future<AppLifecycleListener> listenToAdhkarNotificationTaps(
  GoRouter router, {
  NotificationService? notifications,
  TasbeehReminderRepository? reminderRepository,
  DateTime Function() now = DateTime.now,
}) async {
  final service = notifications ?? getIt<NotificationService>();
  final reminderRepo = reminderRepository ?? getIt<TasbeehReminderRepository>();
  final lifecycle = AppLifecycleListener(
    onResume: () =>
        unawaited(_cancelTasbeehFollowUpOnResume(service, reminderRepo, now)),
  );
  await service.ensureInitialized();
  void open(String? payload) {
    if (payload == TasbeehNotification.payload) {
      router.go('/tasbeeh');
      return;
    }
    final categoryKey = AdhkarNotification.categoryKeyFrom(payload);
    if (categoryKey != null) router.go('/reader/$categoryKey');
  }

  final launchPayload = service.launchPayload;
  if (launchPayload != null) open(launchPayload);
  service.taps.listen(open);
  return lifecycle;
}

Future<void> _cancelTasbeehFollowUpOnResume(
  NotificationService service,
  TasbeehReminderRepository repository,
  DateTime Function() now,
) async {
  final settings = await repository.read();
  if (!settings.enabled) return;
  if (!isTasbeehFollowUpWindow(now(), settings.minutesOfDay)) return;
  await service.cancelExact(TasbeehNotification.followUpId);
}

Future<void> openReminder(
  BuildContext context,
  String categoryKey,
  String categoryTitle,
) async {
  final cubit = getIt<ReminderCubit>();
  try {
    await cubit.load(categoryKey);
    if (!context.mounted) return;
    final state = cubit.state;
    if (state is ReminderReady && state.blocked) {
      await ReminderSheet.showGuidance(context, cubit);
      await cubit.refreshPermissionFlags();
      final after = cubit.state;
      if (!context.mounted || after is! ReminderReady || after.blocked) {
        return;
      }
    }
    if (!context.mounted) return;
    await ReminderSheet.show(context, cubit, categoryTitle: categoryTitle);
  } finally {
    await cubit.close();
  }
}

String readerCategoryTitle(BuildContext context, String categoryKey) {
  final state = context.read<ReaderCubit>().state;
  return state is ReaderLoaded ? state.categoryTitle : categoryKey;
}

Future<void> deleteCategoryReminders(String categoryKey) async {
  final cubit = getIt<ReminderCubit>();
  try {
    await cubit.categoryDeleted(categoryKey);
  } finally {
    await cubit.close();
  }
}

Future<void> _pushAndReload(
  BuildContext context,
  String path,
  Future<void> Function() reload,
) async {
  await context.push(path);
  if (!context.mounted) return;
  await reload();
}

List<String> _textsOf<T>(
  List<T> items,
  String Function(T item) textOf,
  bool Function(T item) isExcluded,
) => [
  for (final item in items)
    if (!isExcluded(item)) textOf(item),
];

Future<void> openReaderEditor(
  BuildContext context,
  ReaderCubit cubit,
  String categoryKey,
) async {
  await _pushAndReload(context, '/reader/$categoryKey', () async {
    if (!cubit.isClosed) await cubit.refreshCategory();
  });
}

Future<void> openZikrForm(
  BuildContext context,
  CategoryEditorCubit cubit, {
  EditorItem? entry,
}) async {
  final state = cubit.state;
  final siblingTexts = state is CategoryEditorReady
      ? _textsOf(
          state.items,
          (each) => each.item.text,
          (each) => each.item.id == entry?.item.id,
        )
      : const <String>[];
  final saved = await ZikrFormSheet.show(
    context,
    initialItem: entry?.item,
    isOriginal: entry?.isOriginal ?? false,
    existingTexts: siblingTexts,
  );
  if (saved == null || !context.mounted) return;
  if (entry == null) {
    cubit.addItem(saved);
  } else {
    cubit.updateItem(saved);
  }
}

Widget buildTasbeehHomeSection(BuildContext context) {
  final cubit = context.read<TasbeehCubit>();
  return TasbeehHomeSection(
    onPresetSelected: (text) =>
        unawaited(_addPresetAndOpen(context, cubit, text)),
    onCreatePressed: () => unawaited(showTasbeehForm(context, cubit)),
    onOptionsPressed: () => unawaited(_showTasbeehHomeOptions(context, cubit)),
    onContinuePressed: () => unawaited(_openTasbeeh(context, cubit)),
  );
}

Future<void> _showTasbeehHomeOptions(
  BuildContext context,
  TasbeehCubit cubit,
) async {
  final action = await TasbeehOptionsSheet.show(
    context,
    isEnabled: cubit.state is TasbeehLoaded,
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case TasbeehOptionsAction.reminder:
      await _openTasbeehReminder(context, cubit);
    case TasbeehOptionsAction.settings:
      await _openTasbeehSettings(context, cubit);
    case TasbeehOptionsAction.list:
      await showTasbeehItems(context, cubit);
    case TasbeehOptionsAction.create:
      await showTasbeehForm(context, cubit);
  }
}

Future<void> _openTasbeehReminder(
  BuildContext context,
  TasbeehCubit cubit,
) async {
  final reminderCubit = getIt<TasbeehReminderCubit>();
  try {
    await reminderCubit.load();
    if (!context.mounted) return;
    await reminderCubit.syncOnOpen(tasbeehReminderContent(context));
    if (!context.mounted) return;
    await cubit.withVolumeCovered(
      () => showTasbeehReminderSheet(context, reminderCubit),
    );
  } finally {
    await reminderCubit.close();
  }
}

Future<void> _openTasbeehSettings(
  BuildContext context,
  TasbeehCubit cubit,
) async {
  final state = cubit.state;
  if (state is! TasbeehLoaded) return;
  await cubit.withVolumeCovered(
    () => AdhkarSettingsSheet.show(
      context,
      settings: state.settings,
      onSave: cubit.updateSettings,
    ),
  );
}

Future<void> _openTasbeeh(BuildContext context, TasbeehCubit cubit) async {
  await _pushAndReload(context, '/tasbeeh', () async {
    if (!cubit.isClosed) await cubit.load();
  });
}

Future<void> _addPresetAndOpen(
  BuildContext context,
  TasbeehCubit cubit,
  String text,
) async {
  final result = await cubit.addPreset(text);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    AppToast.showError(context, result.failure);
    return;
  }
  await _openTasbeeh(context, cubit);
}

Widget buildAdhkarHomeSection(BuildContext context) => AdhkarHomeSection(
  onCategoryTap: (category) => unawaited(_openReader(context, category.key)),
  onCategoryLongPress: (category) =>
      unawaited(_showCategoryActions(context, category)),
  onAddCategoryTap: () => unawaited(_openCategoryCreator(context)),
  onOptionsPressed: () => unawaited(_showAdhkarHomeOptions(context)),
);

Future<void> _showAdhkarHomeOptions(BuildContext context) async {
  final action = await AdhkarHomeOptionsSheet.show(context);
  if (action == null || !context.mounted) return;
  switch (action) {
    case AdhkarHomeOptionsAction.settings:
      await _showReadingSettings(context);
    case AdhkarHomeOptionsAction.addCategory:
      await _openCategoryCreator(context);
  }
}

Future<void> _showCategoryActions(
  BuildContext context,
  AzkarCategory category,
) async {
  final cubit = context.read<CategoriesCubit>();
  final state = cubit.state;
  if (state is! CategoriesLoaded) return;
  final custom = await getIt<CustomAzkarRepository>().read();
  if (!context.mounted) return;
  final action = await AdhkarCategoryActionsSheet.show(
    context,
    categoryTitle: category.title,
    isFavorite: state.isFavorite(category.key),
    isCustom: custom.hasCustomCategory(category.key),
    isBuiltInModified: custom.isBuiltInModified(category.key),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case AdhkarCategoryAction.pin:
    case AdhkarCategoryAction.unpin:
      await _toggleFavorite(context, cubit, category.key);
    case AdhkarCategoryAction.reminder:
      await openReminder(context, category.key, category.title);
    case AdhkarCategoryAction.edit:
      await _pushAndReload(context, '/editor/${category.key}', cubit.load);
    case AdhkarCategoryAction.delete:
      await _deleteCategory(context, cubit, category);
    case AdhkarCategoryAction.restore:
      await _restoreCategory(context, cubit, category);
  }
}

Future<void> _toggleFavorite(
  BuildContext context,
  CategoriesCubit cubit,
  String categoryKey,
) async {
  final result = await cubit.toggleFavorite(categoryKey);
  if (result is FailureResult<void> && context.mounted) {
    AppToast.showError(context, result.failure);
  }
}

Future<void> _deleteCategory(
  BuildContext context,
  CategoriesCubit cubit,
  AzkarCategory category,
) async {
  final confirmed = await AppDialog.showConfirm(
    context,
    title: context.l10n.categoryDeleteTitle,
    message: context.l10n.categoryDeleteMessage,
    confirmLabel: context.l10n.delete,
    isDestructive: true,
  );
  if (!confirmed || !context.mounted) return;
  final result = await cubit.deleteCustomCategory(category.key);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    AppToast.showError(context, result.failure);
    return;
  }
  await deleteCategoryReminders(category.key);
}

Future<void> _restoreCategory(
  BuildContext context,
  CategoriesCubit cubit,
  AzkarCategory category,
) async {
  final confirmed = await AppDialog.showConfirm(
    context,
    title: context.l10n.categoryRestoreTitle,
    message: context.l10n.categoryRestoreMessage,
    confirmLabel: context.l10n.restoreAction,
  );
  if (!confirmed || !context.mounted) return;
  final result = await cubit.restoreBuiltInCategory(category.key);
  if (result is FailureResult<void> && context.mounted) {
    AppToast.showError(context, result.failure);
  }
}

Future<void> _openReader(BuildContext context, String categoryKey) async {
  await _pushAndReload(
    context,
    '/reader/$categoryKey',
    () => context.read<CategoriesCubit>().load(),
  );
}

Future<void> _openCategoryCreator(BuildContext context) async {
  await _pushAndReload(
    context,
    '/editor/new',
    () => context.read<CategoriesCubit>().load(),
  );
}

Future<void> _showReadingSettings(BuildContext context) async {
  final cubit = context.read<ReadingSettingsCubit>();
  await cubit.load();
  if (!context.mounted) return;
  final state = cubit.state;
  if (state is! ReadingSettingsLoaded) return;
  await AdhkarSettingsSheet.show(
    context,
    settings: state.settings,
    onSave: cubit.update,
  );
}

Future<void> showTasbeehItems(BuildContext context, TasbeehCubit cubit) async {
  await cubit.withVolumeCovered(() async {
    if (!context.mounted) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.tasbeehList,
      closeTooltip: context.l10n.adhkarBack,
      trailingActions: [
        AppTextButton(
          buttonKey: const ValueKey('tasbeeh_list_create_button'),
          label: context.l10n.tasbeehCreate,
          leadingIcon: AppIcons.add,
          onPressed: () {
            context.popRoot();
            unawaited(showTasbeehForm(context, cubit));
          },
        ),
      ],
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
                unawaited(showTasbeehForm(context, cubit, item: item));
              },
              onDelete: (item) =>
                  unawaited(confirmDeleteTasbeeh(sheetContext, cubit, item)),
            );
          },
        ),
      ),
    );
  });
}

Future<void> _selectItem(
  BuildContext context,
  TasbeehCubit cubit,
  TasbeehItem item,
) async {
  final result = await cubit.select(item.id);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    AppToast.showError(context, result.failure);
    return;
  }
  context.pop();
}

Future<void> showTasbeehForm(
  BuildContext context,
  TasbeehCubit cubit, {
  TasbeehItem? item,
}) async {
  final state = cubit.state;
  final existingTexts = state is TasbeehLoaded
      ? _textsOf(
          state.items,
          (each) => each.text,
          (each) => each.id == item?.id,
        )
      : const <String>[];
  await cubit.withVolumeCovered(() async {
    if (!context.mounted) return;
    await TasbeehFormSheet.show(
      context,
      title: item == null ? context.l10n.tasbeehCreate : context.l10n.edit,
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
          if (context.mounted) AppToast.showError(context, result.failure);
          return false;
        }
        return true;
      },
    );
  });
}

Future<void> confirmDeleteTasbeeh(
  BuildContext context,
  TasbeehCubit cubit,
  TasbeehItem item,
) async {
  await cubit.withVolumeCovered(() async {
    if (!context.mounted) return;
    final confirmed = await AppDialog.showConfirm(
      context,
      title: context.l10n.tasbeehDeleteTitle,
      message: context.l10n.tasbeehDeleteMessage,
      confirmLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (confirmed && !cubit.isClosed) {
      final result = await cubit.deleteItem(item.id);
      if (result is FailureResult<void> && context.mounted) {
        AppToast.showError(context, result.failure);
      }
    }
  });
}
