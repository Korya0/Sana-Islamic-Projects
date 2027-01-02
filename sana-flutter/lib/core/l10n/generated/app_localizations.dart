import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @homeTab.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTab;

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'سَـنَـا'**
  String get appTitle;

  /// No description provided for @appNumberThousand.
  ///
  /// In ar, this message translates to:
  /// **'ألف'**
  String get appNumberThousand;

  /// No description provided for @appNumberMillion.
  ///
  /// In ar, this message translates to:
  /// **'مليون'**
  String get appNumberMillion;

  /// No description provided for @appNumberBillion.
  ///
  /// In ar, this message translates to:
  /// **'مليار'**
  String get appNumberBillion;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما'**
  String get errorGeneric;

  /// No description provided for @errorUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get errorUnknown;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get errorNetwork;

  /// No description provided for @errorValidation.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من البيانات المدخلة'**
  String get errorValidation;

  /// No description provided for @errorPageNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة غير موجودة'**
  String get errorPageNotFound;

  /// No description provided for @stateErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get stateErrorTitle;

  /// No description provided for @stateRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get stateRetry;

  /// No description provided for @adhkarSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get adhkarSectionTitle;

  /// No description provided for @adhkarOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات'**
  String get adhkarOptions;

  /// No description provided for @adhkarAddCategory.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر'**
  String get adhkarAddCategory;

  /// No description provided for @adhkarAddManual.
  ///
  /// In ar, this message translates to:
  /// **'إضافة يدوية'**
  String get adhkarAddManual;

  /// No description provided for @adhkarAddFromLibrary.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من أذكار التطبيق'**
  String get adhkarAddFromLibrary;

  /// No description provided for @adhkarPickerConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إضافة المحدد ({count})'**
  String adhkarPickerConfirm(int count);

  /// No description provided for @adhkarShortcutMorning.
  ///
  /// In ar, this message translates to:
  /// **'الصباح'**
  String get adhkarShortcutMorning;

  /// No description provided for @adhkarShortcutEvening.
  ///
  /// In ar, this message translates to:
  /// **'المساء'**
  String get adhkarShortcutEvening;

  /// No description provided for @adhkarShortcutSleep.
  ///
  /// In ar, this message translates to:
  /// **'النوم'**
  String get adhkarShortcutSleep;

  /// No description provided for @adhkarShortcutAfterPrayer.
  ///
  /// In ar, this message translates to:
  /// **'بعد الصلاة'**
  String get adhkarShortcutAfterPrayer;

  /// No description provided for @adhkarHisnMuslim.
  ///
  /// In ar, this message translates to:
  /// **'حصن المسلم'**
  String get adhkarHisnMuslim;

  /// No description provided for @adhkarRuqyah.
  ///
  /// In ar, this message translates to:
  /// **'الرقية الشرعية'**
  String get adhkarRuqyah;

  /// No description provided for @adhkarComprehensiveDuas.
  ///
  /// In ar, this message translates to:
  /// **'أدعية جامعة'**
  String get adhkarComprehensiveDuas;

  /// No description provided for @adhkarFamilyDuas.
  ///
  /// In ar, this message translates to:
  /// **'أدعية الأهل'**
  String get adhkarFamilyDuas;

  /// No description provided for @adhkarQuranDuas.
  ///
  /// In ar, this message translates to:
  /// **'الأدعية القرآنية'**
  String get adhkarQuranDuas;

  /// No description provided for @adhkarMyCategoriesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكاري'**
  String get adhkarMyCategoriesTitle;

  /// No description provided for @adhkarFavoritePin.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت في الرئيسية'**
  String get adhkarFavoritePin;

  /// No description provided for @adhkarFavoriteUnpin.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التثبيت'**
  String get adhkarFavoriteUnpin;

  /// No description provided for @adhkarFavoritePinned.
  ///
  /// In ar, this message translates to:
  /// **'مثبّت في المفضلة'**
  String get adhkarFavoritePinned;

  /// No description provided for @adhkarCounterHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للعدّ'**
  String get adhkarCounterHint;

  /// No description provided for @adhkarCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get adhkarCopy;

  /// No description provided for @adhkarCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get adhkarCopied;

  /// No description provided for @adhkarCopyError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر نسخ الذكر'**
  String get adhkarCopyError;

  /// No description provided for @adhkarReadProgress.
  ///
  /// In ar, this message translates to:
  /// **'تم قراءة {completed} من {total}'**
  String adhkarReadProgress(int completed, int total);

  /// No description provided for @adhkarPrevious.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get adhkarPrevious;

  /// No description provided for @adhkarNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get adhkarNext;

  /// No description provided for @adhkarExitTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء القراءة؟'**
  String get adhkarExitTitle;

  /// No description provided for @adhkarExitMessage.
  ///
  /// In ar, this message translates to:
  /// **'لسه فيه أذكار بدأتها ومكملتهاش. الخروج دلوقتي هيضيّع العدّ الحالي.'**
  String get adhkarExitMessage;

  /// No description provided for @adhkarExitConfirm.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get adhkarExitConfirm;

  /// No description provided for @adhkarExitCancel.
  ///
  /// In ar, this message translates to:
  /// **'استمرار'**
  String get adhkarExitCancel;

  /// No description provided for @adhkarCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تم إتمام الأذكار'**
  String get adhkarCompleted;

  /// No description provided for @adhkarCompletedMessage.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله! خلّصت أذكار القسم. تحب تخرج ولا تكمل براحتك؟'**
  String get adhkarCompletedMessage;

  /// No description provided for @adhkarDecrementOne.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص واحد'**
  String get adhkarDecrementOne;

  /// No description provided for @adhkarResetCounter.
  ///
  /// In ar, this message translates to:
  /// **'تصفير العداد'**
  String get adhkarResetCounter;

  /// No description provided for @adhkarResetCounterTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفير العداد؟'**
  String get adhkarResetCounterTitle;

  /// No description provided for @adhkarResetCounterMessage.
  ///
  /// In ar, this message translates to:
  /// **'هيتصفّر عدّاد الذكر الحالي. متأكد؟'**
  String get adhkarResetCounterMessage;

  /// No description provided for @tasbeehResetCounterMessage.
  ///
  /// In ar, this message translates to:
  /// **'هيتصفّر عدّاد السبحة الحالية، وإحصاءات اليوم هتفضل زي ما هي. متأكد؟'**
  String get tasbeehResetCounterMessage;

  /// No description provided for @adhkarResetCounterConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تصفير'**
  String get adhkarResetCounterConfirm;

  /// No description provided for @adhkarRemainingCount.
  ///
  /// In ar, this message translates to:
  /// **'باقي {remaining} من {total}'**
  String adhkarRemainingCount(String remaining, String total);

  /// No description provided for @adhkarEmptyItems.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أذكار في هذا القسم'**
  String get adhkarEmptyItems;

  /// No description provided for @adhkarBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get adhkarBack;

  /// No description provided for @tasbeehTitle.
  ///
  /// In ar, this message translates to:
  /// **'السبحة'**
  String get tasbeehTitle;

  /// No description provided for @tasbeehChooseZikr.
  ///
  /// In ar, this message translates to:
  /// **'اختر ذكر'**
  String get tasbeehChooseZikr;

  /// No description provided for @tasbeehCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء سبحة'**
  String get tasbeehCreate;

  /// No description provided for @tasbeehContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التسبيح'**
  String get tasbeehContinue;

  /// No description provided for @tasbeehPresetSalatAlaNabi.
  ///
  /// In ar, this message translates to:
  /// **'اللهم صلِّ على محمد'**
  String get tasbeehPresetSalatAlaNabi;

  /// No description provided for @tasbeehPresetIstighfar.
  ///
  /// In ar, this message translates to:
  /// **'أستغفر الله'**
  String get tasbeehPresetIstighfar;

  /// No description provided for @tasbeehPresetAlhamdulillah.
  ///
  /// In ar, this message translates to:
  /// **'الحمد لله'**
  String get tasbeehPresetAlhamdulillah;

  /// No description provided for @tasbeehList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة السبح'**
  String get tasbeehList;

  /// No description provided for @tasbeehItemsProgress.
  ///
  /// In ar, this message translates to:
  /// **'السبحة {current} من {total}'**
  String tasbeehItemsProgress(int current, int total);

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @tasbeehEmptyList.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سبح محفوظة'**
  String get tasbeehEmptyList;

  /// No description provided for @tasbeehTextLabel.
  ///
  /// In ar, this message translates to:
  /// **'نص السبحة'**
  String get tasbeehTextLabel;

  /// No description provided for @tasbeehTargetLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد المرات (اختياري)'**
  String get tasbeehTargetLabel;

  /// No description provided for @textTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب 3 حروف عربية على الأقل'**
  String get textTooShort;

  /// No description provided for @textDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'الذكر ده موجود بالفعل'**
  String get textDuplicate;

  /// No description provided for @targetInvalid.
  ///
  /// In ar, this message translates to:
  /// **'من 1 لـ {max}'**
  String targetInvalid(String max);

  /// No description provided for @tasbeehItemGoalTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلصت هدف السبحة'**
  String get tasbeehItemGoalTitle;

  /// No description provided for @tasbeehItemGoalMessage.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله! خلّصت هدف «{zikr}». تقدر تبدأ جولة جديدة أو تكمل براحتك.'**
  String tasbeehItemGoalMessage(String zikr);

  /// No description provided for @tasbeehNewRound.
  ///
  /// In ar, this message translates to:
  /// **'جولة جديدة'**
  String get tasbeehNewRound;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @tasbeehStatsToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tasbeehStatsToday;

  /// No description provided for @tasbeehStatsBestDay.
  ///
  /// In ar, this message translates to:
  /// **'أفضل يوم'**
  String get tasbeehStatsBestDay;

  /// No description provided for @tasbeehStatsStreak.
  ///
  /// In ar, this message translates to:
  /// **'أيام متتالية'**
  String get tasbeehStatsStreak;

  /// No description provided for @tasbeehReminderLabel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get tasbeehReminderLabel;

  /// No description provided for @tasbeehReminderChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تذكير السبحة'**
  String get tasbeehReminderChannelName;

  /// No description provided for @tasbeehReminderChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات التذكير اليومي بالتسبيح'**
  String get tasbeehReminderChannelDescription;

  /// No description provided for @tasbeehReminderNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'لسه مكمّلتش ورد التسبيح النهارده'**
  String get tasbeehReminderNotificationTitle;

  /// No description provided for @tasbeehReminderNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'كمّل سبحتك'**
  String get tasbeehReminderNotificationBody;

  /// No description provided for @tasbeehReminderFollowUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'وردك مش هياخد ٣ دقايق'**
  String get tasbeehReminderFollowUpTitle;

  /// No description provided for @tasbeehReminderFollowUpBody.
  ///
  /// In ar, this message translates to:
  /// **'كمّل سبحتك'**
  String get tasbeehReminderFollowUpBody;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @discardChangesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التعديلات؟'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In ar, this message translates to:
  /// **'فيه تعديلات مش محفوظة. متأكد إنك عايز تقفل؟'**
  String get discardChangesMessage;

  /// No description provided for @discardChangesConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get discardChangesConfirm;

  /// No description provided for @discardChangesCancel.
  ///
  /// In ar, this message translates to:
  /// **'استمرار'**
  String get discardChangesCancel;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @tasbeehDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف السبحة؟'**
  String get tasbeehDeleteTitle;

  /// No description provided for @tasbeehDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'هتتحذف نهائيًا. متأكد؟'**
  String get tasbeehDeleteMessage;

  /// No description provided for @categoryEditorCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'قسم جديد'**
  String get categoryEditorCreateTitle;

  /// No description provided for @categoryEditorEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القسم'**
  String get categoryEditorEditTitle;

  /// No description provided for @categoryEditorNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم قسم الأذكار'**
  String get categoryEditorNameLabel;

  /// No description provided for @categoryEditorAddZikr.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر'**
  String get categoryEditorAddZikr;

  /// No description provided for @categoryEditorEmptyItems.
  ///
  /// In ar, this message translates to:
  /// **'أضف ذكرًا واحدًا على الأقل'**
  String get categoryEditorEmptyItems;

  /// No description provided for @categoryEditorNameTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب 3 حروف عربية على الأقل'**
  String get categoryEditorNameTooShort;

  /// No description provided for @categoryEditorNameDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'الاسم ده موجود بالفعل'**
  String get categoryEditorNameDuplicate;

  /// No description provided for @categoryEditorNameTooLong.
  ///
  /// In ar, this message translates to:
  /// **'الاسم أطول من {max} حرف'**
  String categoryEditorNameTooLong(int max);

  /// No description provided for @categoryEditorEditItem.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الذكر'**
  String get categoryEditorEditItem;

  /// No description provided for @categoryEditorRemoveItem.
  ///
  /// In ar, this message translates to:
  /// **'حذف الذكر'**
  String get categoryEditorRemoveItem;

  /// No description provided for @categoryEditorReorder.
  ///
  /// In ar, this message translates to:
  /// **'اسحب للترتيب'**
  String get categoryEditorReorder;

  /// No description provided for @zikrFormCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر'**
  String get zikrFormCreateTitle;

  /// No description provided for @zikrFormEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الذكر'**
  String get zikrFormEditTitle;

  /// No description provided for @zikrFormTextLabel.
  ///
  /// In ar, this message translates to:
  /// **'نص الذكر'**
  String get zikrFormTextLabel;

  /// No description provided for @zikrFormTargetLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد المرات (اختياري)'**
  String get zikrFormTargetLabel;

  /// No description provided for @categoryMenuEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القسم'**
  String get categoryMenuEdit;

  /// No description provided for @categoryMenuDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف القسم'**
  String get categoryMenuDelete;

  /// No description provided for @categoryMenuRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الأصل'**
  String get categoryMenuRestore;

  /// No description provided for @categoryDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف القسم؟'**
  String get categoryDeleteTitle;

  /// No description provided for @categoryDeleteMessage.
  ///
  /// In ar, this message translates to:
  /// **'هيتحذف نهائيًا هو وكل أذكاره اللي ضفتها. متأكد؟'**
  String get categoryDeleteMessage;

  /// No description provided for @categoryRestoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الأصل؟'**
  String get categoryRestoreTitle;

  /// No description provided for @categoryRestoreMessage.
  ///
  /// In ar, this message translates to:
  /// **'هتتشال كل تعديلاتك على القسم ده وترجع الأذكار الأصلية زي ما نزلت. متأكد؟'**
  String get categoryRestoreMessage;

  /// No description provided for @restoreAction.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get restoreAction;

  /// No description provided for @adhkarSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get adhkarSettingsTitle;

  /// No description provided for @adhkarHapticsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز عند العدّ'**
  String get adhkarHapticsLabel;

  /// No description provided for @adhkarVolumeCountingLabel.
  ///
  /// In ar, this message translates to:
  /// **'العدّ بأزرار الصوت'**
  String get adhkarVolumeCountingLabel;

  /// No description provided for @adhkarVolumeCountingUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'العدّ بأزرار الصوت متاح على أندرويد فقط'**
  String get adhkarVolumeCountingUnsupported;

  /// No description provided for @adhkarCountCooldownLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهلة بين العدّات'**
  String get adhkarCountCooldownLabel;

  /// No description provided for @adhkarFontSizeLabel.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get adhkarFontSizeLabel;

  /// No description provided for @adhkarFontSample.
  ///
  /// In ar, this message translates to:
  /// **'أ'**
  String get adhkarFontSample;

  /// No description provided for @adhkarFontPreview.
  ///
  /// In ar, this message translates to:
  /// **'سبحان الله وبحمده، سبحان الله العظيم'**
  String get adhkarFontPreview;

  /// No description provided for @adhkarReminderChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الأذكار'**
  String get adhkarReminderChannelName;

  /// No description provided for @adhkarReminderChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات تذكير قراءة الأذكار'**
  String get adhkarReminderChannelDescription;

  /// No description provided for @reminderSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'التذكير'**
  String get reminderSheetTitle;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get reminderTimeLabel;

  /// No description provided for @reminderNoTime.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدد'**
  String get reminderNoTime;

  /// No description provided for @reminderPickTime.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الوقت'**
  String get reminderPickTime;

  /// No description provided for @reminderWeekdaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'أيام التكرار'**
  String get reminderWeekdaysLabel;

  /// No description provided for @reminderPermissionNeeded.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات محظورة؛ فعّلها عشان يوصلك التذكير.'**
  String get reminderPermissionNeeded;

  /// No description provided for @reminderPermissionFromSettings.
  ///
  /// In ar, this message translates to:
  /// **'لو مش ظاهر طلب السماح تاني: فعّل الإشعارات من إعدادات التطبيق.'**
  String get reminderPermissionFromSettings;

  /// No description provided for @reminderAllow.
  ///
  /// In ar, this message translates to:
  /// **'السماح'**
  String get reminderAllow;

  /// No description provided for @reminderExactAlarmNeeded.
  ///
  /// In ar, this message translates to:
  /// **'صلاحية المنبهات الدقيقة مش مفعّلة.'**
  String get reminderExactAlarmNeeded;

  /// No description provided for @reminderBatteryGuidance.
  ///
  /// In ar, this message translates to:
  /// **'استثناء البطارية بيخلّي التذكير يشتغل في الخلفية.'**
  String get reminderBatteryGuidance;

  /// No description provided for @reminderOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get reminderOpenSettings;

  /// No description provided for @reminderRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف التذكير'**
  String get reminderRemove;

  /// No description provided for @reminderBudgetFull.
  ///
  /// In ar, this message translates to:
  /// **'وصلت للحد الأقصى: 5 أقسام بتذكيرات.'**
  String get reminderBudgetFull;

  /// No description provided for @reminderWebUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'التذكير غير متاح على المتصفح.'**
  String get reminderWebUnsupported;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكارك مستنياك'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'لسه مكملتش أذكار النهارده؟ {category} مستنياك.'**
  String reminderNotificationBody(String category);

  /// No description provided for @weekdaySaturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdaySunday;

  /// No description provided for @weekdayMonday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFriday;

  /// No description provided for @locationPermissionDeniedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض إذن الموقع'**
  String get locationPermissionDeniedTitle;

  /// No description provided for @locationUnavailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك'**
  String get locationUnavailableTitle;

  /// No description provided for @locationSettingsError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح إعدادات الموقع'**
  String get locationSettingsError;

  /// No description provided for @qiblaHeader.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get qiblaHeader;

  /// No description provided for @qiblaHomeCardSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديد اتجاه القبلة بالبوصلة'**
  String get qiblaHomeCardSubtitle;

  /// No description provided for @qiblaPermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إلى إذن الموقع'**
  String get qiblaPermissionTitle;

  /// No description provided for @qiblaPermissionStep1.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «السماح بالموقع».'**
  String get qiblaPermissionStep1;

  /// No description provided for @qiblaPermissionStep2.
  ///
  /// In ar, this message translates to:
  /// **'اختر «أثناء استخدام التطبيق» لحساب اتجاه القبلة.'**
  String get qiblaPermissionStep2;

  /// No description provided for @qiblaAllow.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالموقع'**
  String get qiblaAllow;

  /// No description provided for @permissionDeniedOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات التطبيق.'**
  String get permissionDeniedOpenSettings;

  /// No description provided for @permissionDeniedPermissions.
  ///
  /// In ar, this message translates to:
  /// **'ادخل إلى «الأذونات».'**
  String get permissionDeniedPermissions;

  /// No description provided for @qiblaDeniedStep3.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن «الموقع» واضغط عليه.'**
  String get qiblaDeniedStep3;

  /// No description provided for @permissionDeniedAllow.
  ///
  /// In ar, this message translates to:
  /// **'اختر «السماح» ثم ارجع للتطبيق.'**
  String get permissionDeniedAllow;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @qiblaFailedStep1.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من تفعيل خدمة الموقع (GPS) على جهازك.'**
  String get qiblaFailedStep1;

  /// No description provided for @qiblaFailedStep2.
  ///
  /// In ar, this message translates to:
  /// **'حاول الاقتراب من نافذة أو مكان مفتوح لتحسين الإشارة.'**
  String get qiblaFailedStep2;

  /// No description provided for @qiblaOpenLocationSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح إعدادات الموقع'**
  String get qiblaOpenLocationSettings;

  /// No description provided for @qiblaUnsupportedTitle.
  ///
  /// In ar, this message translates to:
  /// **'جهازك لا يدعم البوصلة'**
  String get qiblaUnsupportedTitle;

  /// No description provided for @qiblaUnsupportedMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا يحتوي هذا الجهاز على حساس البوصلة المغناطيسية المطلوب لتحديد اتجاه القبلة.'**
  String get qiblaUnsupportedMessage;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @qiblaFacing.
  ///
  /// In ar, this message translates to:
  /// **'أنت تواجه القبلة'**
  String get qiblaFacing;

  /// No description provided for @qiblaHoldInDirection.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت هاتفك في هذا الاتجاه بهدوء.'**
  String get qiblaHoldInDirection;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In ar, this message translates to:
  /// **'استدر نحو اليمين'**
  String get qiblaTurnRight;

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In ar, this message translates to:
  /// **'استدر نحو اليسار'**
  String get qiblaTurnLeft;

  /// No description provided for @qiblaTurnGuidance.
  ///
  /// In ar, this message translates to:
  /// **'واصل الدوران ببطء حتى تواجه القبلة.'**
  String get qiblaTurnGuidance;

  /// No description provided for @qiblaWaitingForHeading.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار قراءة البوصلة'**
  String get qiblaWaitingForHeading;

  /// No description provided for @qiblaWaitingForHeadingGuidance.
  ///
  /// In ar, this message translates to:
  /// **'حرّك الهاتف برفق حتى تبدأ البوصلة بالقراءة.'**
  String get qiblaWaitingForHeadingGuidance;

  /// No description provided for @qiblaCompassSemantics.
  ///
  /// In ar, this message translates to:
  /// **'بوصلة اتجاه القبلة'**
  String get qiblaCompassSemantics;

  /// No description provided for @qiblaLowAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'دقة البوصلة منخفضة'**
  String get qiblaLowAccuracy;

  /// No description provided for @qiblaPlaceFlat.
  ///
  /// In ar, this message translates to:
  /// **'ضع الهاتف على سطح مستوٍ'**
  String get qiblaPlaceFlat;

  /// No description provided for @qiblaFlatSurfaceGuidance.
  ///
  /// In ar, this message translates to:
  /// **'أبعد الهاتف عن المعادن والمغناطيس وضعْه بشكل مستوٍ.'**
  String get qiblaFlatSurfaceGuidance;

  /// No description provided for @qiblaDegreesLabel.
  ///
  /// In ar, this message translates to:
  /// **'{degrees}°'**
  String qiblaDegreesLabel(int degrees);

  /// No description provided for @qiblaDistanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'{distance} كم'**
  String qiblaDistanceLabel(String distance);

  /// No description provided for @namesOfAllahTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الله الحسنى'**
  String get namesOfAllahTitle;

  /// No description provided for @namesOfAllahSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'٩٩ اسماً بمعانيها وأدلتها'**
  String get namesOfAllahSubtitle;

  /// No description provided for @namesOfAllahSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن اسم أو معنى...'**
  String get namesOfAllahSearchHint;

  /// No description provided for @namesOfAllahSearchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسماء مطابقة لبحثك'**
  String get namesOfAllahSearchEmpty;

  /// No description provided for @namesOfAllahClearSearch.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get namesOfAllahClearSearch;

  /// No description provided for @namesOfAllahLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل أسماء الله الحسنى'**
  String get namesOfAllahLoadError;

  /// No description provided for @namesOfAllahMeaningLabel.
  ///
  /// In ar, this message translates to:
  /// **'المعنى المختصر'**
  String get namesOfAllahMeaningLabel;

  /// No description provided for @namesOfAllahExplanationLabel.
  ///
  /// In ar, this message translates to:
  /// **'الشرح'**
  String get namesOfAllahExplanationLabel;

  /// No description provided for @namesOfAllahQuranEvidenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأدلة من القرآن الكريم'**
  String get namesOfAllahQuranEvidenceLabel;

  /// No description provided for @namesOfAllahHadithEvidenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأدلة من السنة النبوية'**
  String get namesOfAllahHadithEvidenceLabel;

  /// No description provided for @namesOfAllahScholarlyStatementsLabel.
  ///
  /// In ar, this message translates to:
  /// **'أقوال العلماء'**
  String get namesOfAllahScholarlyStatementsLabel;

  /// No description provided for @namesOfAllahRelatedNamesLabel.
  ///
  /// In ar, this message translates to:
  /// **'أسماء مرتبطة'**
  String get namesOfAllahRelatedNamesLabel;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @quranInitError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز المصحف'**
  String get quranInitError;

  /// No description provided for @quranStartReading.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ القراءة'**
  String get quranStartReading;

  /// No description provided for @quranReadingTitle.
  ///
  /// In ar, this message translates to:
  /// **'قراءة القرآن'**
  String get quranReadingTitle;

  /// No description provided for @quranIndex.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس'**
  String get quranIndex;

  /// No description provided for @quranBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'الفواصل'**
  String get quranBookmarks;

  /// No description provided for @quranAudio.
  ///
  /// In ar, this message translates to:
  /// **'صوت'**
  String get quranAudio;

  /// No description provided for @quranTafsir.
  ///
  /// In ar, this message translates to:
  /// **'تفسير'**
  String get quranTafsir;

  /// No description provided for @quranTasmeeEnabled.
  ///
  /// In ar, this message translates to:
  /// **'التسميع مفعّل'**
  String get quranTasmeeEnabled;

  /// No description provided for @quranTasmeeDisabled.
  ///
  /// In ar, this message translates to:
  /// **'التسميع معطّل'**
  String get quranTasmeeDisabled;

  /// No description provided for @quranTasmee.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get quranTasmee;

  /// No description provided for @quranAutoScrollEnabled.
  ///
  /// In ar, this message translates to:
  /// **'التمرير مفعّل'**
  String get quranAutoScrollEnabled;

  /// No description provided for @quranAutoScrollDisabled.
  ///
  /// In ar, this message translates to:
  /// **'التمرير معطّل'**
  String get quranAutoScrollDisabled;

  /// No description provided for @quranFonts.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط'**
  String get quranFonts;

  /// No description provided for @microphonePermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إلى إذن الميكروفون'**
  String get microphonePermissionTitle;

  /// No description provided for @microphonePermissionStep.
  ///
  /// In ar, this message translates to:
  /// **'اسمح باستخدام الميكروفون لتشغيل وضع التسميع وتقييم التلاوة.'**
  String get microphonePermissionStep;

  /// No description provided for @microphoneAllow.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالميكروفون'**
  String get microphoneAllow;

  /// No description provided for @microphoneDeniedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض إذن الميكروفون'**
  String get microphoneDeniedTitle;

  /// No description provided for @microphoneDeniedSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن «الميكروفون» واضغط عليه.'**
  String get microphoneDeniedSearch;

  /// No description provided for @microphonePermissionError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من إذن الميكروفون أو طلبه'**
  String get microphonePermissionError;

  /// No description provided for @microphoneSettingsError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح إعدادات إذن الميكروفون'**
  String get microphoneSettingsError;

  /// No description provided for @quranShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get quranShare;

  /// No description provided for @quranShareSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الآية كصورة'**
  String get quranShareSheetTitle;

  /// No description provided for @quranShareAction.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الصورة'**
  String get quranShareAction;

  /// No description provided for @quranShareThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get quranShareThemeLight;

  /// No description provided for @quranShareThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get quranShareThemeDark;

  /// No description provided for @quranShareOverflowWarning.
  ///
  /// In ar, this message translates to:
  /// **'الآيات المختارة أطول من مساحة الصورة الواحدة. قلّل عدد الآيات لتتمكن من المشاركة.'**
  String get quranShareOverflowWarning;

  /// No description provided for @quranShareExportError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء الصورة أو مشاركتها'**
  String get quranShareExportError;

  /// No description provided for @quranShareFilePrefix.
  ///
  /// In ar, this message translates to:
  /// **'sana_ayah'**
  String get quranShareFilePrefix;

  /// No description provided for @imageShareSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كصورة'**
  String get imageShareSheetTitle;

  /// No description provided for @imageShareExportError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء الصورة أو مشاركتها'**
  String get imageShareExportError;

  /// No description provided for @namesOfAllahDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الاسم'**
  String get namesOfAllahDetailTitle;

  /// No description provided for @imageShareFilePrefix.
  ///
  /// In ar, this message translates to:
  /// **'sana_share'**
  String get imageShareFilePrefix;

  /// No description provided for @adhkarProgressPosition.
  ///
  /// In ar, this message translates to:
  /// **'{current} / {total}'**
  String adhkarProgressPosition(int current, int total);

  /// No description provided for @themeModeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار المظهر'**
  String get themeModeTitle;

  /// No description provided for @themeModeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeModeDark;

  /// No description provided for @themeModeSystem.
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get themeModeSystem;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
