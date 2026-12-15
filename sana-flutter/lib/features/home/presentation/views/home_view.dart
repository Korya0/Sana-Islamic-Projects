import 'package:flutter/material.dart';

import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/theme/app_spacing.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/controls/app_button.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';

// Placeholder home.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // TEMP preview: overlays showcase (remove after visual check).
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          context.topPadding + AppSpacing.s16,
          AppSpacing.s16,
          context.screenBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.appTitle,
              style: AppTextStyles.font16W700Brand(context),
            ),
            const AppGap(AppSpacing.s24),
            AppButton(
              label: 'شيت عادي مع حفظ',
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'شيت عادي',
                body: const Text(
                  'هذا محتوى الشيت العادي مع زر حفظ مفعّل في الهيدر.',
                ),
                saveText: 'حفظ',
                onSave: () {},
                isSaveEnabled: true,
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'شيت طويل قابل للسكرول',
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'شيت طويل',
                body: const SizedBox(
                  height: 900,
                  child: Text('محتوى طويل جداً للتجربة والسكرول داخل الشيت.'),
                ),
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'شيت بدون سحب ولا إغلاق خارجي',
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'شيت مقيّد',
                body: const Text('لا سحب ولا إغلاق بالنقر في الخارج.'),
                isDismissible: false,
                enableDrag: false,
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'شيت بحالة حفظ جارية',
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'جارٍ الحفظ',
                body: const Text('زر الحفظ هنا في حالة تحميل ومعطّل.'),
                saveText: 'حفظ',
                onSave: () {},
                isSaving: true,
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'شيت بزر حفظ معطّل',
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'حفظ معطّل',
                body: const Text('زر الحفظ هنا معطّل ويظهر بلون باهت.'),
                saveText: 'حفظ',
                onSave: () {},
              ),
            ),
            const AppGap(AppSpacing.s24),
            AppButton(
              label: 'حوار عادي',
              onPressed: () => AppDialog.show(
                context,
                title: 'حوار عادي',
                content: const Text('هذا محتوى الحوار العادي مع زرين.'),
                outlineLabel: 'إلغاء',
                onOutlinePressed: () => Navigator.of(context).pop(),
                primaryLabel: 'تأكيد',
                onPrimaryPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'حوار بمحتوى طويل',
              onPressed: () => AppDialog.show(
                context,
                title: 'حوار طويل',
                content: const SizedBox(
                  height: 900,
                  child: Text('محتوى طويل جداً للتجربة والسكرول داخل الحوار.'),
                ),
                primaryLabel: 'حسناً',
                onPrimaryPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'حوار غير قابل للإغلاق بالخارج',
              onPressed: () => AppDialog.show(
                context,
                title: 'حوار مقيّد',
                content: const Text('النقر في الخارج لن يغلق هذا الحوار.'),
                primaryLabel: 'فهمت',
                onPrimaryPressed: () => Navigator.of(context).pop(),
                isDismissible: false,
              ),
            ),
            const AppGap(AppSpacing.s24),
            AppButton(
              label: 'توست نجاح',
              onPressed: () => AppToast.show(
                context,
                'تم الحفظ بنجاح',
                type: AppToastType.success,
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'توست خطأ',
              onPressed: () => AppToast.show(
                context,
                'حدث خطأ غير متوقع',
                type: AppToastType.error,
              ),
            ),
            const AppGap(AppSpacing.s12),
            AppButton(
              label: 'توست معلومات',
              onPressed: () => AppToast.show(context, 'هذه معلومة للعرض فقط'),
            ),
          ],
        ),
      ),
    );
  }
}
