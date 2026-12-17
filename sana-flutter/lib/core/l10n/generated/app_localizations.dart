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

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'سَـنَـا'**
  String get appTitle;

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

  /// No description provided for @adhkarEmptyCategories.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فئات أذكار متاحة حاليًا'**
  String get adhkarEmptyCategories;

  /// No description provided for @adhkarAddCategory.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكر'**
  String get adhkarAddCategory;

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

  /// No description provided for @adhkarVirtue.
  ///
  /// In ar, this message translates to:
  /// **'الفضل'**
  String get adhkarVirtue;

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

  /// No description provided for @adhkarPlayAudio.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الصوت'**
  String get adhkarPlayAudio;

  /// No description provided for @adhkarPauseAudio.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الصوت'**
  String get adhkarPauseAudio;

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

  /// No description provided for @adhkarRemainingCount.
  ///
  /// In ar, this message translates to:
  /// **'باقي {remaining} من {total}'**
  String adhkarRemainingCount(int remaining, int total);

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

  /// No description provided for @tasbeehPresetSubhanAllah.
  ///
  /// In ar, this message translates to:
  /// **'سبحان الله'**
  String get tasbeehPresetSubhanAllah;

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

  /// No description provided for @tasbeehEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get tasbeehEdit;

  /// No description provided for @tasbeehDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get tasbeehDelete;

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

  /// No description provided for @tasbeehTextTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب 3 حروف عربية على الأقل'**
  String get tasbeehTextTooShort;

  /// No description provided for @tasbeehTextDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'الذكر ده موجود بالفعل'**
  String get tasbeehTextDuplicate;

  /// No description provided for @tasbeehTargetInvalid.
  ///
  /// In ar, this message translates to:
  /// **'من 1 لـ 9999'**
  String get tasbeehTargetInvalid;

  /// No description provided for @tasbeehSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get tasbeehSave;

  /// No description provided for @tasbeehDiscardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التعديلات؟'**
  String get tasbeehDiscardTitle;

  /// No description provided for @tasbeehDiscardMessage.
  ///
  /// In ar, this message translates to:
  /// **'فيه تعديلات مش محفوظة. متأكد إنك عايز تقفل؟'**
  String get tasbeehDiscardMessage;

  /// No description provided for @tasbeehDiscardConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get tasbeehDiscardConfirm;

  /// No description provided for @tasbeehDiscardCancel.
  ///
  /// In ar, this message translates to:
  /// **'استمرار'**
  String get tasbeehDiscardCancel;

  /// No description provided for @tasbeehCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get tasbeehCancel;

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
