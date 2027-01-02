import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/utils/helpers/arabic_text.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_top_bar.dart';
import 'package:sana/core/widgets/app_skeleton.dart';
import 'package:sana/core/widgets/controls/app_text_button.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/presentation/adhkar_navigation.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';
import 'package:sana/features/adhkar/presentation/widgets/editor/editor_item_tile.dart';

/// Full-screen category editor (spec Part 3): the name field with its red
/// required mark beside the add-zikr action, and the reorderable item
/// list. Closing with unsaved changes asks first. The zikr form itself is a
/// separate route the callbacks open.
class CategoryEditorView extends StatefulWidget {
  const CategoryEditorView({super.key});

  @override
  State<CategoryEditorView> createState() => _CategoryEditorViewState();
}

class _CategoryEditorViewState extends State<CategoryEditorView> {
  final TextEditingController _nameController = TextEditingController();

  /// The state name already pushed into the controller; reset on reload so
  /// a re-load (after restore) re-seeds the field.
  String? _seededName;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryEditorCubit, CategoryEditorState>(
      builder: (context, state) {
        if (state is CategoryEditorLoading) _seededName = null;
        final ready = state is CategoryEditorReady ? state : null;
        _syncName(ready);
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            _handleClose(context);
          },
          child: Scaffold(
            appBar: AppTopBar(
              title: _title(context, ready),
              backTooltip: context.l10n.back,
              onBackPressed: () => _handleClose(context),
              trailing: AppTextButton(
                label: context.l10n.save,
                buttonKey: const ValueKey('category_editor_save'),
                textStyle: AppTextStyles.font14W700Primary(context),
                color: context.colors.textBrand,
                onPressed: (ready?.canSave ?? false)
                    ? () => _save(context)
                    : null,
              ),
            ),
            body: Padding(
              padding: EdgeInsetsDirectional.only(
                start: context.screenPaddingX,
                end: context.screenPaddingX,
              ),
              child: Column(
                children: [
                  const AppGap(AppSpacing.s12),
                  Expanded(
                    child: switch (state) {
                      CategoryEditorLoading() => const AppDelayedSkeleton(
                        loading: true,
                        skeleton: _EditorSkeleton(),
                        child: SizedBox.shrink(),
                      ),
                      CategoryEditorFailed(:final failure) =>
                        AppStateContent.error(
                          context,
                          message: failure.message(context.l10n),
                          onRetry: () => unawaited(
                            context.read<CategoryEditorCubit>().load(),
                          ),
                        ),
                      CategoryEditorReady() => _buildBody(context, state),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _title(BuildContext context, CategoryEditorReady? ready) {
    if (ready == null) return '';
    return ready.mode == CategoryEditorMode.create
        ? context.l10n.categoryEditorCreateTitle
        : context.l10n.categoryEditorEditTitle;
  }

  void _syncName(CategoryEditorReady? ready) {
    if (ready == null || _seededName != null) return;
    _nameController.text = ready.name;
    _seededName = ready.name;
  }

  Widget _buildBody(BuildContext context, CategoryEditorReady state) {
    final cubit = context.read<CategoryEditorCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: AppTextField(
                key: const ValueKey('category_editor_name_field'),
                controller: _nameController,
                labelText: context.l10n.categoryEditorNameLabel,
                isRequired: true,
                enabled: state.nameEditable,
                errorText: _nameError(context, state),
                inputFormatters: AppInputFormatters.arabicText(
                  maxLength: AdhkarLimits.customCategoryNameMax,
                ),
                onChanged: cubit.updateName,
              ),
            ),
            const AppGap.horizontal(AppSpacing.s8),
            AppTextButton(
              label: context.l10n.adhkarAddCategory,
              buttonKey: const ValueKey('category_editor_add_item'),
              leadingIcon: AppIcons.add,
              textStyle: AppTextStyles.font12W700Brand(context),
              onPressed: () => unawaited(
                openZikrForm(context, context.read<CategoryEditorCubit>()),
              ),
            ),
          ],
        ),
        const AppGap(AppSpacing.s12),
        Expanded(
          child: state.items.isEmpty
              ? AppStateContent(
                  icon: AppIcons.empty,
                  title: context.l10n.categoryEditorEmptyItems,
                  variant: AppStateVariant.inline,
                )
              : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: EdgeInsets.zero,
                  itemCount: state.items.length,
                  onReorderItem: cubit.move,
                  // The navigation-bar inset rides inside the scroll after the
                  // last item, so no row is ever clipped under it.
                  footer: AppGap(context.screenBottom),
                  // No tint or elevation on the dragged row: it keeps its own
                  // bordered look while following the finger.
                  proxyDecorator: (child, index, animation) => child,
                  itemBuilder: (context, index) {
                    final entry = state.items[index];
                    return Padding(
                      key: ValueKey('category_editor_item_${entry.item.id}'),
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacing.s8,
                      ),
                      child: EditorItemTile(
                        entry: entry,
                        dragIndex: index,
                        onEditPressed: () => unawaited(
                          openZikrForm(
                            context,
                            context.read<CategoryEditorCubit>(),
                            entry: entry,
                          ),
                        ),
                        onRemovePressed: () => cubit.removeItem(entry.item.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// Live message under the name field; null while empty or valid.
  String? _nameError(BuildContext context, CategoryEditorReady state) {
    if (!state.nameEditable) return null;
    final name = ArabicText.normalize(state.name);
    if (name.isEmpty) return null;
    if (name.length > AdhkarLimits.customCategoryNameMax) {
      return context.l10n.categoryEditorNameTooLong(
        AdhkarLimits.customCategoryNameMax,
      );
    }
    if (!ArabicText.hasLetters(name)) {
      return context.l10n.textTooShort;
    }
    if (ArabicText.isDuplicate(name, state.existingNames)) {
      return context.l10n.categoryEditorNameDuplicate;
    }
    return null;
  }

  Future<void> _save(BuildContext context) async {
    final cubit = context.read<CategoryEditorCubit>();
    final current = cubit.state;
    // A second tap landing before the rebuild must not pop on a no-op.
    if (current is! CategoryEditorReady || !current.canSave) return;
    final result = await cubit.save();
    if (!context.mounted) return;
    if (result is FailureResult<void>) {
      AppToast.showError(context, result.failure);
      return;
    }
    context.popOrHome();
  }

  Future<void> _handleClose(BuildContext context) async {
    final state = context.read<CategoryEditorCubit>().state;
    final isDirty = state is CategoryEditorReady && state.isDirty;
    if (!isDirty) {
      context.popOrHome();
      return;
    }
    final discard = await AppDialog.showDiscardConfirm(context);
    if (discard && context.mounted) context.popOrHome();
  }
}

class _EditorSkeleton extends StatelessWidget {
  const _EditorSkeleton();

  // Fake rows for the loading bones only.
  static const int _items = 2;

  @override
  Widget build(BuildContext context) {
    final sample = context.l10n.adhkarFontPreview;
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AppTextField(
                  labelText: context.l10n.categoryEditorNameLabel,
                ),
              ),
              const AppGap.horizontal(AppSpacing.s8),
              Skeleton.keep(
                child: AppTextButton(
                  label: context.l10n.adhkarAddCategory,
                  leadingIcon: AppIcons.add,
                  textStyle: AppTextStyles.font12W700Brand(context),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const AppGap(AppSpacing.s12),
          for (var index = 0; index < _items; index++) ...[
            if (index > 0) const AppGap(AppSpacing.s8),
            EditorItemTile(
              entry: EditorItem(
                item: AzkarItem(
                  id: '${index + 1}',
                  text: sample,
                  targetCount: 1,
                ),
                isOriginal: false,
              ),
              dragIndex: index,
              onEditPressed: () {},
              onRemovePressed: () {},
            ),
          ],
        ],
      ),
    );
  }
}
