// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'سَـنَـا';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get errorUnknown => 'حدث خطأ غير متوقع';

  @override
  String get errorNetwork => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorValidation => 'تحقق من البيانات المدخلة';

  @override
  String get errorPageNotFound => 'الصفحة غير موجودة';

  @override
  String get stateErrorTitle => 'حدث خطأ';

  @override
  String get stateRetry => 'حاول مرة أخرى';

  @override
  String get adhkarSectionTitle => 'الأذكار';

  @override
  String get adhkarOptions => 'خيارات';

  @override
  String get adhkarEmptyCategories => 'لا توجد فئات أذكار متاحة حاليًا';

  @override
  String get adhkarAddCategory => 'إضافة ذكر';
}
