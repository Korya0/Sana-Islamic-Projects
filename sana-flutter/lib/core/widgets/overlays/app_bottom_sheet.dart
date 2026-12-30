import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

abstract final class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget body,
    String? saveText,
    VoidCallback? onSave,
    bool isSaveEnabled = false,
    ValueListenable<bool>? saveEnabled,
    bool isSaving = false,
    String? closeTooltip,
    Key? saveKey,
    bool isDismissible = true,
    bool enableDrag = true,
    VoidCallback? onClose,
    List<Widget>? trailingActions,
  }) {
    Widget header(bool enabled) => AppSheetHeader(
      title: title,
      onDismiss: onClose ?? context.popRoot,
      onSave: onSave,
      saveText: saveText,
      isSaveEnabled: enabled,
      isSaving: isSaving,
      closeTooltip: closeTooltip,
      saveKey: saveKey,
      trailingActions: trailingActions,
    );

    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: AppColorsCommon.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: context.keyboardHeight),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: context.maxSheetHeight),
          child: Material(
            color: context.colors.secondaryScaffoldBackgroundColor,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.r24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (enableDrag)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s8),
                    child: Container(
                      width: AppSpacing.s48,
                      height: AppSpacing.s4,
                      decoration: BoxDecoration(
                        color: context.colors.dividerColor,
                        borderRadius: BorderRadius.circular(AppRadius.r24),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.s16,
                    AppSpacing.s4,
                    AppSpacing.s16,
                    0,
                  ),
                  child: saveEnabled == null
                      ? header(isSaveEnabled)
                      : ValueListenableBuilder<bool>(
                          valueListenable: saveEnabled,
                          builder: (context, enabled, _) => header(enabled),
                        ),
                ),
                const AppDivider(),
                Flexible(
                  child: SingleChildScrollView(
                    // The system-bar clearance lives inside the scroll
                    // padding (not in a spacer below the viewport), so
                    // content scrolls and clips at the sheet's own bottom
                    // edge while still resting clear of the phone's
                    // navigation buttons at the end of the scroll.
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.s16,
                      AppSpacing.s16,
                      AppSpacing.s16,
                      context.screenBottom + AppSpacing.s16,
                    ),
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
