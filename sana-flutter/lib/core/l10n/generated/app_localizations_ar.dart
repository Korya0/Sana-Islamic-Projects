// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get homeTab => 'الرئيسية';

  @override
  String get appTitle => 'سَـنَـا';

  @override
  String get appNumberThousand => 'ألف';

  @override
  String get appNumberMillion => 'مليون';

  @override
  String get appNumberBillion => 'مليار';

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
  String get adhkarAddCategory => 'إضافة ذكر';

  @override
  String get adhkarAddManual => 'إضافة يدوية';

  @override
  String get adhkarAddFromLibrary => 'اختيار من أذكار التطبيق';

  @override
  String adhkarPickerConfirm(int count) {
    return 'إضافة المحدد ($count)';
  }

  @override
  String get adhkarShortcutMorning => 'الصباح';

  @override
  String get adhkarShortcutEvening => 'المساء';

  @override
  String get adhkarShortcutSleep => 'النوم';

  @override
  String get adhkarShortcutAfterPrayer => 'بعد الصلاة';

  @override
  String get adhkarHisnMuslim => 'حصن المسلم';

  @override
  String get adhkarRuqyah => 'الرقية الشرعية';

  @override
  String get adhkarComprehensiveDuas => 'أدعية جامعة';

  @override
  String get adhkarFamilyDuas => 'أدعية الأهل';

  @override
  String get adhkarQuranDuas => 'الأدعية القرآنية';

  @override
  String get adhkarMyCategoriesTitle => 'أذكاري';

  @override
  String get adhkarFavoritePin => 'تثبيت في الرئيسية';

  @override
  String get adhkarFavoriteUnpin => 'إلغاء التثبيت';

  @override
  String get adhkarFavoritePinned => 'مثبّت في المفضلة';

  @override
  String get adhkarCounterHint => 'اضغط للعدّ';

  @override
  String get adhkarCopy => 'نسخ';

  @override
  String get adhkarCopied => 'تم النسخ';

  @override
  String get adhkarCopyError => 'تعذّر نسخ الذكر';

  @override
  String adhkarReadProgress(int completed, int total) {
    return 'تم قراءة $completed من $total';
  }

  @override
  String get adhkarPrevious => 'السابق';

  @override
  String get adhkarNext => 'التالي';

  @override
  String get adhkarExitTitle => 'إنهاء القراءة؟';

  @override
  String get adhkarExitMessage =>
      'لسه فيه أذكار بدأتها ومكملتهاش. الخروج دلوقتي هيضيّع العدّ الحالي.';

  @override
  String get adhkarExitConfirm => 'خروج';

  @override
  String get adhkarExitCancel => 'استمرار';

  @override
  String get adhkarCompleted => 'تم إتمام الأذكار';

  @override
  String get adhkarCompletedMessage =>
      'ما شاء الله! خلّصت أذكار القسم. تحب تخرج ولا تكمل براحتك؟';

  @override
  String get adhkarDecrementOne => 'إنقاص واحد';

  @override
  String get adhkarResetCounter => 'تصفير العداد';

  @override
  String get adhkarResetCounterTitle => 'تصفير العداد؟';

  @override
  String get adhkarResetCounterMessage => 'هيتصفّر عدّاد الذكر الحالي. متأكد؟';

  @override
  String get tasbeehResetCounterMessage =>
      'هيتصفّر عدّاد السبحة الحالية، وإحصاءات اليوم هتفضل زي ما هي. متأكد؟';

  @override
  String get adhkarResetCounterConfirm => 'تصفير';

  @override
  String adhkarRemainingCount(String remaining, String total) {
    return 'باقي $remaining من $total';
  }

  @override
  String get adhkarEmptyItems => 'لا توجد أذكار في هذا القسم';

  @override
  String get adhkarBack => 'رجوع';

  @override
  String get tasbeehTitle => 'السبحة';

  @override
  String get tasbeehChooseZikr => 'اختر ذكر';

  @override
  String get tasbeehCreate => 'إنشاء سبحة';

  @override
  String get tasbeehContinue => 'متابعة التسبيح';

  @override
  String get tasbeehPresetSalatAlaNabi => 'اللهم صلِّ على محمد';

  @override
  String get tasbeehPresetIstighfar => 'أستغفر الله';

  @override
  String get tasbeehPresetAlhamdulillah => 'الحمد لله';

  @override
  String get tasbeehList => 'قائمة السبح';

  @override
  String tasbeehItemsProgress(int current, int total) {
    return 'السبحة $current من $total';
  }

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get tasbeehEmptyList => 'لا توجد سبح محفوظة';

  @override
  String get tasbeehTextLabel => 'نص السبحة';

  @override
  String get tasbeehTargetLabel => 'عدد المرات (اختياري)';

  @override
  String get textTooShort => 'اكتب 3 حروف عربية على الأقل';

  @override
  String get textDuplicate => 'الذكر ده موجود بالفعل';

  @override
  String targetInvalid(String max) {
    return 'من 1 لـ $max';
  }

  @override
  String get tasbeehItemGoalTitle => 'خلصت هدف السبحة';

  @override
  String tasbeehItemGoalMessage(String zikr) {
    return 'ما شاء الله! خلّصت هدف «$zikr». تقدر تبدأ جولة جديدة أو تكمل براحتك.';
  }

  @override
  String get tasbeehNewRound => 'جولة جديدة';

  @override
  String get close => 'إغلاق';

  @override
  String get tasbeehStatsToday => 'اليوم';

  @override
  String get tasbeehStatsBestDay => 'أفضل يوم';

  @override
  String get tasbeehStatsStreak => 'أيام متتالية';

  @override
  String get tasbeehReminderLabel => 'تذكير يومي';

  @override
  String get tasbeehReminderChannelName => 'تذكير السبحة';

  @override
  String get tasbeehReminderChannelDescription =>
      'إشعارات التذكير اليومي بالتسبيح';

  @override
  String get tasbeehReminderNotificationTitle =>
      'لسه مكمّلتش ورد التسبيح النهارده';

  @override
  String get tasbeehReminderNotificationBody => 'كمّل سبحتك';

  @override
  String get tasbeehReminderFollowUpTitle => 'وردك مش هياخد ٣ دقايق';

  @override
  String get tasbeehReminderFollowUpBody => 'كمّل سبحتك';

  @override
  String get save => 'حفظ';

  @override
  String get discardChangesTitle => 'تجاهل التعديلات؟';

  @override
  String get discardChangesMessage =>
      'فيه تعديلات مش محفوظة. متأكد إنك عايز تقفل؟';

  @override
  String get discardChangesConfirm => 'تجاهل';

  @override
  String get discardChangesCancel => 'استمرار';

  @override
  String get cancel => 'إلغاء';

  @override
  String get tasbeehDeleteTitle => 'حذف السبحة؟';

  @override
  String get tasbeehDeleteMessage => 'هتتحذف نهائيًا. متأكد؟';

  @override
  String get categoryEditorCreateTitle => 'قسم جديد';

  @override
  String get categoryEditorEditTitle => 'تعديل القسم';

  @override
  String get categoryEditorNameLabel => 'اسم قسم الأذكار';

  @override
  String get categoryEditorAddZikr => 'إضافة ذكر';

  @override
  String get categoryEditorEmptyItems => 'أضف ذكرًا واحدًا على الأقل';

  @override
  String get categoryEditorNameTooShort => 'اكتب 3 حروف عربية على الأقل';

  @override
  String get categoryEditorNameDuplicate => 'الاسم ده موجود بالفعل';

  @override
  String categoryEditorNameTooLong(int max) {
    return 'الاسم أطول من $max حرف';
  }

  @override
  String get categoryEditorEditItem => 'تعديل الذكر';

  @override
  String get categoryEditorRemoveItem => 'حذف الذكر';

  @override
  String get categoryEditorReorder => 'اسحب للترتيب';

  @override
  String get zikrFormCreateTitle => 'إضافة ذكر';

  @override
  String get zikrFormEditTitle => 'تعديل الذكر';

  @override
  String get zikrFormTextLabel => 'نص الذكر';

  @override
  String get zikrFormTargetLabel => 'عدد المرات (اختياري)';

  @override
  String get categoryMenuEdit => 'تعديل القسم';

  @override
  String get categoryMenuDelete => 'حذف القسم';

  @override
  String get categoryMenuRestore => 'استعادة الأصل';

  @override
  String get categoryDeleteTitle => 'حذف القسم؟';

  @override
  String get categoryDeleteMessage =>
      'هيتحذف نهائيًا هو وكل أذكاره اللي ضفتها. متأكد؟';

  @override
  String get categoryRestoreTitle => 'استعادة الأصل؟';

  @override
  String get categoryRestoreMessage =>
      'هتتشال كل تعديلاتك على القسم ده وترجع الأذكار الأصلية زي ما نزلت. متأكد؟';

  @override
  String get restoreAction => 'استعادة';

  @override
  String get adhkarSettingsTitle => 'الإعدادات';

  @override
  String get adhkarHapticsLabel => 'الاهتزاز عند العدّ';

  @override
  String get adhkarVolumeCountingLabel => 'العدّ بأزرار الصوت';

  @override
  String get adhkarVolumeCountingUnsupported =>
      'العدّ بأزرار الصوت متاح على أندرويد فقط';

  @override
  String get adhkarCountCooldownLabel => 'مهلة بين العدّات';

  @override
  String get adhkarFontSizeLabel => 'حجم الخط';

  @override
  String get adhkarFontSample => 'أ';

  @override
  String get adhkarFontPreview => 'سبحان الله وبحمده، سبحان الله العظيم';

  @override
  String get adhkarReminderChannelName => 'تذكيرات الأذكار';

  @override
  String get adhkarReminderChannelDescription => 'إشعارات تذكير قراءة الأذكار';

  @override
  String get reminderSheetTitle => 'التذكير';

  @override
  String get reminderTimeLabel => 'الوقت';

  @override
  String get reminderNoTime => 'لم يُحدد';

  @override
  String get reminderPickTime => 'اختيار الوقت';

  @override
  String get reminderWeekdaysLabel => 'أيام التكرار';

  @override
  String get reminderPermissionNeeded =>
      'الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.';

  @override
  String get reminderPermissionFromSettings =>
      'لو مش ظاهر طلب السماح تاني: فعّل الإشعارات من إعدادات التطبيق.';

  @override
  String get reminderAllow => 'السماح';

  @override
  String get reminderExactAlarmNeeded => 'صلاحية المنبهات الدقيقة مش مفعّلة.';

  @override
  String get reminderBatteryGuidance =>
      'استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.';

  @override
  String get reminderOpenSettings => 'فتح الإعدادات';

  @override
  String get reminderRemove => 'حذف التذكير';

  @override
  String get reminderBudgetFull => 'وصلت للحد الأقصى: 5 أقسام بتذكيرات.';

  @override
  String get reminderWebUnsupported => 'التذكير غير متاح على المتصفح.';

  @override
  String get reminderNotificationTitle => 'أذكارك مستنياك';

  @override
  String reminderNotificationBody(String category) {
    return 'لسه مكملتش أذكار النهارده؟ $category مستنياك.';
  }

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get locationPermissionDeniedTitle => 'تم رفض إذن الموقع';

  @override
  String get locationUnavailableTitle => 'تعذّر تحديد موقعك';

  @override
  String get locationSettingsError => 'تعذّر فتح إعدادات الموقع';

  @override
  String get qiblaHeader => 'القبلة';

  @override
  String get qiblaHomeCardSubtitle => 'تحديد اتجاه القبلة بالبوصلة';

  @override
  String get qiblaPermissionTitle => 'نحتاج إلى إذن الموقع';

  @override
  String get qiblaPermissionStep1 => 'اضغط «السماح بالموقع».';

  @override
  String get qiblaPermissionStep2 =>
      'اختر «أثناء استخدام التطبيق» لحساب اتجاه القبلة.';

  @override
  String get qiblaAllow => 'السماح بالموقع';

  @override
  String get permissionDeniedOpenSettings => 'افتح إعدادات التطبيق.';

  @override
  String get permissionDeniedPermissions => 'ادخل إلى «الأذونات».';

  @override
  String get qiblaDeniedStep3 => 'ابحث عن «الموقع» واضغط عليه.';

  @override
  String get permissionDeniedAllow => 'اختر «السماح» ثم ارجع للتطبيق.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get qiblaFailedStep1 => 'تأكد من تفعيل خدمة الموقع (GPS) على جهازك.';

  @override
  String get qiblaFailedStep2 =>
      'حاول الاقتراب من نافذة أو مكان مفتوح لتحسين الإشارة.';

  @override
  String get qiblaOpenLocationSettings => 'فتح إعدادات الموقع';

  @override
  String get qiblaUnsupportedTitle => 'جهازك لا يدعم البوصلة';

  @override
  String get qiblaUnsupportedMessage =>
      'لا يحتوي هذا الجهاز على حساس البوصلة المغناطيسية المطلوب لتحديد اتجاه القبلة.';

  @override
  String get back => 'رجوع';

  @override
  String get qiblaFacing => 'أنت تواجه القبلة';

  @override
  String get qiblaHoldInDirection => 'ثبّت هاتفك في هذا الاتجاه بهدوء.';

  @override
  String get qiblaTurnRight => 'استدر نحو اليمين';

  @override
  String get qiblaTurnLeft => 'استدر نحو اليسار';

  @override
  String get qiblaTurnGuidance => 'واصل الدوران ببطء حتى تواجه القبلة.';

  @override
  String get qiblaWaitingForHeading => 'بانتظار قراءة البوصلة';

  @override
  String get qiblaWaitingForHeadingGuidance =>
      'حرّك الهاتف برفق حتى تبدأ البوصلة بالقراءة.';

  @override
  String get qiblaCompassSemantics => 'بوصلة اتجاه القبلة';

  @override
  String get qiblaLowAccuracy => 'دقة البوصلة منخفضة';

  @override
  String get qiblaPlaceFlat => 'ضع الهاتف على سطح مستوٍ';

  @override
  String get qiblaFlatSurfaceGuidance =>
      'أبعد الهاتف عن المعادن والمغناطيس وضعْه بشكل مستوٍ.';

  @override
  String qiblaDegreesLabel(int degrees) {
    return '$degrees°';
  }

  @override
  String qiblaDistanceLabel(String distance) {
    return '$distance كم';
  }

  @override
  String get namesOfAllahTitle => 'أسماء الله الحسنى';

  @override
  String get namesOfAllahSubtitle => '٩٩ اسماً بمعانيها وأدلتها';

  @override
  String get namesOfAllahSearchHint => 'ابحث عن اسم أو معنى...';

  @override
  String get namesOfAllahSearchEmpty => 'لا توجد أسماء مطابقة لبحثك';

  @override
  String get namesOfAllahClearSearch => 'مسح البحث';

  @override
  String get namesOfAllahLoadError => 'تعذّر تحميل أسماء الله الحسنى';

  @override
  String get namesOfAllahMeaningLabel => 'المعنى المختصر';

  @override
  String get namesOfAllahExplanationLabel => 'الشرح';

  @override
  String get namesOfAllahQuranEvidenceLabel => 'الأدلة من القرآن الكريم';

  @override
  String get namesOfAllahHadithEvidenceLabel => 'الأدلة من السنة النبوية';

  @override
  String get namesOfAllahScholarlyStatementsLabel => 'أقوال العلماء';

  @override
  String get namesOfAllahRelatedNamesLabel => 'أسماء مرتبطة';

  @override
  String get copy => 'نسخ';

  @override
  String get quranInitError => 'تعذّر تجهيز المصحف';

  @override
  String get quranStartReading => 'ابدأ القراءة';

  @override
  String get quranReadingTitle => 'قراءة القرآن';

  @override
  String get quranIndex => 'الفهرس';

  @override
  String get quranBookmarks => 'الفواصل';

  @override
  String get quranAudio => 'صوت';

  @override
  String get quranTafsir => 'تفسير';

  @override
  String get quranTasmeeEnabled => 'التسميع مفعّل';

  @override
  String get quranTasmeeDisabled => 'التسميع معطّل';

  @override
  String get quranTasmee => 'التسميع';

  @override
  String get quranAutoScrollEnabled => 'التمرير مفعّل';

  @override
  String get quranAutoScrollDisabled => 'التمرير معطّل';

  @override
  String get quranFonts => 'الخطوط';

  @override
  String get microphonePermissionTitle => 'نحتاج إلى إذن الميكروفون';

  @override
  String get microphonePermissionStep =>
      'اسمح باستخدام الميكروفون لتشغيل وضع التسميع وتقييم التلاوة.';

  @override
  String get microphoneAllow => 'السماح بالميكروفون';

  @override
  String get microphoneDeniedTitle => 'تم رفض إذن الميكروفون';

  @override
  String get microphoneDeniedSearch => 'ابحث عن «الميكروفون» واضغط عليه.';

  @override
  String get microphonePermissionError =>
      'تعذّر التحقق من إذن الميكروفون أو طلبه';

  @override
  String get microphoneSettingsError => 'تعذّر فتح إعدادات إذن الميكروفون';

  @override
  String get quranShare => 'مشاركة';

  @override
  String get quranShareSheetTitle => 'مشاركة الآية كصورة';

  @override
  String get quranShareAction => 'مشاركة الصورة';

  @override
  String get quranShareThemeLight => 'فاتح';

  @override
  String get quranShareThemeDark => 'داكن';

  @override
  String get quranShareOverflowWarning =>
      'الآيات المختارة أطول من مساحة الصورة الواحدة. قلّل عدد الآيات لتتمكن من المشاركة.';

  @override
  String get quranShareExportError => 'تعذّر إنشاء الصورة أو مشاركتها';

  @override
  String get quranShareFilePrefix => 'sana_ayah';

  @override
  String get imageShareSheetTitle => 'مشاركة كصورة';

  @override
  String get imageShareExportError => 'تعذّر إنشاء الصورة أو مشاركتها';

  @override
  String get namesOfAllahDetailTitle => 'تفاصيل الاسم';

  @override
  String get imageShareFilePrefix => 'sana_share';

  @override
  String adhkarProgressPosition(int current, int total) {
    return '$current / $total';
  }

  @override
  String get themeModeTitle => 'اختيار المظهر';

  @override
  String get themeModeLight => 'فاتح';

  @override
  String get themeModeDark => 'داكن';

  @override
  String get themeModeSystem => 'النظام';

  @override
  String get settingsTitle => 'الإعدادات';
}
