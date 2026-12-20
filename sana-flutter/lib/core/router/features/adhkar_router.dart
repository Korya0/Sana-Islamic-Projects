import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:sana/core/di/service_locator.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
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
import 'package:sana/features/adhkar/presentation/widgets/reminder/reminder_sheet.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/settings/reading_settings_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh_reminder/tasbeeh_reminder_state.dart';
import 'package:sana/features/adhkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/adhkar/presentation/views/adhkar_reader_view.dart';
import 'package:sana/features/adhkar/presentation/views/category_editor_view.dart';
import 'package:sana/features/adhkar/presentation/views/tasbeeh_view.dart';
import 'package:sana/features/adhkar/presentation/views/zikr_form_view.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_category_actions_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_options_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/adhkar_home_section/adhkar_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/settings/adhkar_settings_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_form_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_home_section.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_items_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_options_sheet.dart';
import 'package:sana/features/adhkar/presentation/widgets/tasbeeh/tasbeeh_reminder_section.dart';

/// Adhkar route fragments and the home section compositions, so the rest of
/// the app touches adhkar through this one file.
abstract final class AdhkarRoutes {
  static const String readerName = 'adhkarReader';
  static const String readerPath = '/reader/:categoryKey';
  static const String tasbeehName = 'tasbeeh';
  static const String tasbeehPath = '/tasbeeh';
  static const String editorName = 'adhkarEditor';
  static const String editorPath = '/editor/:categoryKey';
  static const String zikrFormName = 'adhkarZikrForm';
  static const String zikrFormPath = '/zikr-form';

  /// Path segment that opens the editor in create mode.
  static const String newCategorySegment = 'new';

  static String reader(String categoryKey) => '/reader/$categoryKey';

  /// Editor path for [categoryKey], or for a new category when null.
  static String editor(String? categoryKey) =>
      '/editor/${categoryKey ?? newCategorySegment}';
}

/// Arguments the zikr form route receives through `extra`.
typedef ZikrFormArgs = ({
  AzkarItem? initialItem,
  bool isOriginal,
  List<String> existingTexts,
});

List<RouteBase> adhkarRouteList() => [
  GoRoute(
    name: AdhkarRoutes.readerName,
    path: AdhkarRoutes.readerPath,
    builder: (context, state) {
      final categoryKey = state.pathParameters['categoryKey']!;
      return BlocProvider<ReaderCubit>(
        create: (_) => getIt<ReaderCubit>()..load(categoryKey),
        child: Builder(
          builder: (inner) => AdhkarReaderView(
            categoryKey: categoryKey,
            onEditPressed: () => _openReaderEditor(
              inner,
              inner.read<ReaderCubit>(),
              categoryKey,
            ),
            onReminderPressed: () => _openReminder(
              inner,
              categoryKey,
              _readerCategoryTitle(inner, categoryKey),
            ),
            onCategoryDeleted: () => _deleteCategoryReminders(categoryKey),
          ),
        ),
      );
    },
  ),
  GoRoute(
    name: AdhkarRoutes.editorName,
    path: AdhkarRoutes.editorPath,
    builder: (context, state) {
      final segment = state.pathParameters['categoryKey'];
      final categoryKey = segment == AdhkarRoutes.newCategorySegment
          ? null
          : segment;
      return BlocProvider<CategoryEditorCubit>(
        create: (_) =>
            getIt<CategoryEditorCubit>()..load(categoryKey: categoryKey),
        child: Builder(
          builder: (inner) {
            final cubit = inner.read<CategoryEditorCubit>();
            return CategoryEditorView(
              onBackPressed: () => inner.pop(),
              onAddItemPressed: () => unawaited(_openZikrForm(inner, cubit)),
              onEditItemPressed: (entry) =>
                  unawaited(_openZikrForm(inner, cubit, entry: entry)),
              onSaved: () => inner.pop(),
              onRetry: () => unawaited(cubit.load(categoryKey: categoryKey)),
            );
          },
        ),
      );
    },
  ),
  GoRoute(
    name: AdhkarRoutes.zikrFormName,
    path: AdhkarRoutes.zikrFormPath,
    // The form needs its args from `extra`; a bare deep link is sent home
    // instead of crashing on the cast.
    redirect: (context, state) => state.extra is ZikrFormArgs ? null : '/',
    builder: (context, state) {
      final args = state.extra as ZikrFormArgs;
      return ZikrFormView(
        initialItem: args.initialItem,
        isOriginal: args.isOriginal,
        existingTexts: args.existingTexts,
        onSaved: (item) => context.pop(item),
        onBackPressed: () => context.pop(),
      );
    },
  ),
  GoRoute(
    name: AdhkarRoutes.tasbeehName,
    path: AdhkarRoutes.tasbeehPath,
    builder: (context, state) => BlocProvider<TasbeehReminderCubit>(
      create: (_) => getIt<TasbeehReminderCubit>(),
      child: BlocProvider<TasbeehCubit>(
        create: (_) => getIt<TasbeehCubit>()..load(),
        child: Builder(
          builder: (context) {
            final cubit = context.read<TasbeehCubit>();
            return TasbeehView(
              onListPressed: () => unawaited(_showTasbeehItems(context, cubit)),
              onCreatePressed: () =>
                  unawaited(_showTasbeehForm(context, cubit)),
              onEditPressed: (item) =>
                  unawaited(_showTasbeehForm(context, cubit, item: item)),
              onDeletePressed: (item) =>
                  unawaited(_confirmDeleteTasbeeh(context, cubit, item)),
            );
          },
        ),
      ),
    ),
  ),
];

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
  // Opening the app between the tasbih reminder and its +2h follow-up
  // cancels that day's follow-up, even when the user lands on Home.
  final lifecycle = AppLifecycleListener(
    onResume: () =>
        unawaited(_cancelTasbeehFollowUpOnResume(service, reminderRepo, now)),
  );
  await service.ensureInitialized();
  void open(String? payload) {
    if (payload == TasbeehNotification.payload) {
      router.go(AdhkarRoutes.tasbeehPath);
      return;
    }
    final categoryKey = AdhkarNotification.categoryKeyFrom(payload);
    if (categoryKey != null) router.go(AdhkarRoutes.reader(categoryKey));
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

/// Opens the reminder sheet for [categoryKey] (spec Part 4). While a
/// platform permission is missing, a guidance-only sheet comes first.
Future<void> _openReminder(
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

/// The reader's category title for the reminder sheet; the key stands in
/// while the reader has not loaded.
String _readerCategoryTitle(BuildContext context, String categoryKey) {
  final state = context.read<ReaderCubit>().state;
  return state is ReaderLoaded ? state.categoryTitle : categoryKey;
}

/// Deletes a category's reminders after it was removed (spec line 108);
/// restoring a built-in never brings them back.
Future<void> _deleteCategoryReminders(String categoryKey) async {
  final cubit = getIt<ReminderCubit>();
  try {
    await cubit.categoryDeleted(categoryKey);
  } finally {
    await cubit.close();
  }
}

/// Opens the reader's category editor, then refreshes the live session with
/// the saved content and flags (spec Part 3 line 91).
Future<void> _openReaderEditor(
  BuildContext context,
  ReaderCubit cubit,
  String categoryKey,
) async {
  await context.push(AdhkarRoutes.editor(categoryKey));
  if (!context.mounted || cubit.isClosed) return;
  await cubit.refreshCategory();
}

/// Opens the full-screen zikr form and applies its result to the draft.
Future<void> _openZikrForm(
  BuildContext context,
  CategoryEditorCubit cubit, {
  EditorItem? entry,
}) async {
  final state = cubit.state;
  final siblingTexts = state is CategoryEditorReady
      ? [
          for (final each in state.items)
            if (each.item.id != entry?.item.id) each.item.text,
        ]
      : const <String>[];
  final saved = await context.push<AzkarItem>(
    AdhkarRoutes.zikrFormPath,
    extra: (
      initialItem: entry?.item,
      isOriginal: entry?.isOriginal ?? false,
      existingTexts: siblingTexts,
    ),
  );
  if (saved == null || !context.mounted) return;
  if (entry == null) {
    cubit.addItem(saved);
  } else {
    cubit.updateItem(saved);
  }
}

/// The tasbeeh card above the adhkar section on the main home.
Widget buildTasbeehHomeSection(BuildContext context) {
  final cubit = context.read<TasbeehCubit>();
  return TasbeehHomeSection(
    onPresetSelected: (text) =>
        unawaited(_addPresetAndOpen(context, cubit, text)),
    onOptionsPressed: () => unawaited(_showTasbeehHomeOptions(context, cubit)),
    onContinuePressed: () => unawaited(_openTasbeeh(context, cubit)),
  );
}

/// The tasbeeh options sheet for the home header: the same menu as the
/// tasbeeh screen (reminder, settings, list, create) performed from home.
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
      await _showTasbeehItems(context, cubit);
    case TasbeehOptionsAction.create:
      await _showTasbeehForm(context, cubit);
  }
}

/// Opens the tasbeeh reminder sheet from home: the same permission guidance
/// and draft-save sheet the tasbeeh screen shows.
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
    await cubit.pushVolumeCover();
    try {
      await reminderCubit.refreshPermissionFlags();
      if (!context.mounted) return;
      var state = reminderCubit.state;
      if (state is TasbeehReminderReady && !state.permissionGranted) {
        await showTasbeehReminderPermissionSheet(context, reminderCubit);
        if (!context.mounted) return;
        await reminderCubit.refreshPermissionFlags();
        state = reminderCubit.state;
        if (state is! TasbeehReminderReady || !state.permissionGranted) {
          return;
        }
      }
      if (!context.mounted) return;
      final saveEnabled = ValueNotifier<bool>(false);
      final sectionKey = GlobalKey<TasbeehReminderSectionState>();
      await AppBottomSheet.show<void>(
        context,
        title: context.l10n.tasbeehReminderLabel,
        closeTooltip: context.l10n.adhkarBack,
        saveText: context.l10n.save,
        saveEnabled: saveEnabled,
        onSave: () => unawaited(_saveTasbeehReminder(context, sectionKey)),
        body: TasbeehReminderSection(
          key: sectionKey,
          cubit: reminderCubit,
          saveEnabled: saveEnabled,
        ),
      );
    } finally {
      if (!cubit.isClosed) await cubit.popVolumeCover();
    }
  } finally {
    await reminderCubit.close();
  }
}

Future<void> _saveTasbeehReminder(
  BuildContext context,
  GlobalKey<TasbeehReminderSectionState> sectionKey,
) async {
  final section = sectionKey.currentState;
  if (section == null) return;
  final saved = await section.save();
  if (saved && context.mounted) context.pop();
}

/// Opens the shared reading settings from the tasbeeh home options, saving
/// through the tasbeeh cubit like the tasbeeh screen does.
Future<void> _openTasbeehSettings(
  BuildContext context,
  TasbeehCubit cubit,
) async {
  final state = cubit.state;
  if (state is! TasbeehLoaded) return;
  await cubit.pushVolumeCover();
  try {
    if (!context.mounted) return;
    await AppBottomSheet.show<void>(
      context,
      title: context.l10n.adhkarSettingsTitle,
      closeTooltip: context.l10n.adhkarBack,
      body: AdhkarSettingsSheet(
        settings: state.settings,
        onChanged: (settings) => _saveTasbeehSettings(context, cubit, settings),
      ),
    );
  } finally {
    if (!cubit.isClosed) await cubit.popVolumeCover();
  }
}

Future<bool> _saveTasbeehSettings(
  BuildContext context,
  TasbeehCubit cubit,
  ReadingSettings settings,
) async {
  final result = await cubit.updateSettings(settings);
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
/// reading settings. Reader and editor returns reload the grid so it always
/// shows the latest saved categories (spec Part 5).
Widget buildAdhkarHomeSection(BuildContext context) => AdhkarHomeSection(
  onCategoryTap: (category) => unawaited(_openReader(context, category.key)),
  onCategoryLongPress: (category) =>
      unawaited(_showCategoryActions(context, category)),
  onAddCategoryTap: () => unawaited(_openCategoryCreator(context)),
  onOptionsPressed: () => unawaited(_showAdhkarHomeOptions(context)),
);

/// The adhkar home options sheet: like the reader menu, it opens the
/// shared reading settings or the add-category entry instead of opening
/// the settings sheet directly.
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

/// Category actions for a home card (spec Part 1 lines 26-27): the same
/// set as the reader menu, performed from the home grid.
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
    isCustom: custom.customCategories.any(
      (entry) => entry.category.key == category.key,
    ),
    isBuiltInModified: custom.builtInEditFor(category.key) != null,
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case AdhkarCategoryAction.pin:
    case AdhkarCategoryAction.unpin:
      await _toggleFavorite(context, cubit, category.key);
    case AdhkarCategoryAction.reminder:
      await _openReminder(context, category.key, category.title);
    case AdhkarCategoryAction.edit:
      await context.push(AdhkarRoutes.editor(category.key));
      if (context.mounted) await cubit.load();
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
    _showActionError(context, result.failure.message(context.l10n));
  }
}

Future<void> _deleteCategory(
  BuildContext context,
  CategoriesCubit cubit,
  AzkarCategory category,
) async {
  final confirmed = await _confirmCategoryAction(
    context,
    title: context.l10n.categoryDeleteTitle,
    message: context.l10n.categoryDeleteMessage,
    confirmLabel: context.l10n.delete,
  );
  if (!confirmed || !context.mounted) return;
  final result = await cubit.deleteCustomCategory(category.key);
  if (!context.mounted) return;
  if (result is FailureResult<void>) {
    _showActionError(context, result.failure.message(context.l10n));
    return;
  }
  await _deleteCategoryReminders(category.key);
}

Future<void> _restoreCategory(
  BuildContext context,
  CategoriesCubit cubit,
  AzkarCategory category,
) async {
  final confirmed = await _confirmCategoryAction(
    context,
    title: context.l10n.categoryRestoreTitle,
    message: context.l10n.categoryRestoreMessage,
    confirmLabel: context.l10n.restoreAction,
  );
  if (!confirmed || !context.mounted) return;
  final result = await cubit.restoreBuiltInCategory(category.key);
  if (result is FailureResult<void> && context.mounted) {
    _showActionError(context, result.failure.message(context.l10n));
  }
}

Future<bool> _confirmCategoryAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await AppDialog.show(
    context,
    title: title,
    content: Text(message, style: AppTextStyles.font14W500Secondary(context)),
    outlineLabel: context.l10n.cancel,
    onOutlinePressed: () => Navigator.pop(context, false),
    primaryLabel: confirmLabel,
    onPrimaryPressed: () => Navigator.pop(context, true),
    closeTooltip: context.l10n.cancel,
  );
  return result ?? false;
}

void _showActionError(BuildContext context, String message) {
  AppToast.show(context, message, type: AppToastType.error);
}

Future<void> _openReader(BuildContext context, String categoryKey) async {
  await context.push(AdhkarRoutes.reader(categoryKey));
  if (!context.mounted) return;
  await context.read<CategoriesCubit>().load();
}

Future<void> _openCategoryCreator(BuildContext context) async {
  await context.push(AdhkarRoutes.editor(null));
  if (!context.mounted) return;
  await context.read<CategoriesCubit>().load();
}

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
      outlineLabel: context.l10n.cancel,
      onOutlinePressed: () => context.pop(false),
      primaryLabel: context.l10n.delete,
      onPrimaryPressed: () => context.pop(true),
      closeTooltip: context.l10n.cancel,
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
