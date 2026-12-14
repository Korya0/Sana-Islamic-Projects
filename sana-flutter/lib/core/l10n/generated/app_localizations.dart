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

  /// No description provided for @backButtonTooltip.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get backButtonTooltip;

  /// No description provided for @colorsSection.
  ///
  /// In ar, this message translates to:
  /// **'ألوان الثيم'**
  String get colorsSection;

  /// No description provided for @widgetsSection.
  ///
  /// In ar, this message translates to:
  /// **'الويدجتس الأساسية'**
  String get widgetsSection;

  /// No description provided for @buttonsSection.
  ///
  /// In ar, this message translates to:
  /// **'الأزرار'**
  String get buttonsSection;

  /// No description provided for @buttonPrimary.
  ///
  /// In ar, this message translates to:
  /// **'أساسي'**
  String get buttonPrimary;

  /// No description provided for @buttonOutline.
  ///
  /// In ar, this message translates to:
  /// **'محوّط'**
  String get buttonOutline;

  /// No description provided for @buttonText.
  ///
  /// In ar, this message translates to:
  /// **'نصّي'**
  String get buttonText;

  /// No description provided for @buttonDisabled.
  ///
  /// In ar, this message translates to:
  /// **'معطّل'**
  String get buttonDisabled;

  /// No description provided for @buttonLoading.
  ///
  /// In ar, this message translates to:
  /// **'تحميل'**
  String get buttonLoading;

  /// No description provided for @pressableLabel.
  ///
  /// In ar, this message translates to:
  /// **'اضغطني'**
  String get pressableLabel;

  /// No description provided for @textFieldLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get textFieldLabel;

  /// No description provided for @textFieldHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم هنا'**
  String get textFieldHint;

  /// No description provided for @textFieldError.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get textFieldError;

  /// No description provided for @textFieldPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get textFieldPassword;

  /// No description provided for @showDialog.
  ///
  /// In ar, this message translates to:
  /// **'إظهار حوار'**
  String get showDialog;

  /// No description provided for @dialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان تجريبي'**
  String get dialogTitle;

  /// No description provided for @dialogMessage.
  ///
  /// In ar, this message translates to:
  /// **'هذه رسالة الحوار التجريبية.'**
  String get dialogMessage;

  /// No description provided for @dialogConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get dialogConfirm;

  /// No description provided for @dialogCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get dialogCancel;

  /// No description provided for @showBottomSheet.
  ///
  /// In ar, this message translates to:
  /// **'إظهار ورقة سفلية'**
  String get showBottomSheet;

  /// No description provided for @sheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورقة سفلية'**
  String get sheetTitle;

  /// No description provided for @sheetMessage.
  ///
  /// In ar, this message translates to:
  /// **'محتوى الورقة السفلية التجريبي.'**
  String get sheetMessage;

  /// No description provided for @toastSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم بنجاح'**
  String get toastSuccess;

  /// No description provided for @toastError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get toastError;

  /// No description provided for @toastInfo.
  ///
  /// In ar, this message translates to:
  /// **'معلومة'**
  String get toastInfo;

  /// No description provided for @statesSection.
  ///
  /// In ar, this message translates to:
  /// **'حالات العرض'**
  String get statesSection;

  /// No description provided for @emptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محتوى'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر المحتوى هنا لاحقاً.'**
  String get emptyMessage;

  /// No description provided for @errorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المحتوى.'**
  String get errorMessage;

  /// No description provided for @horizontalScrollSection.
  ///
  /// In ar, this message translates to:
  /// **'سكرول جانبي'**
  String get horizontalScrollSection;

  /// No description provided for @colorGroupBrand.
  ///
  /// In ar, this message translates to:
  /// **'العلامة'**
  String get colorGroupBrand;

  /// No description provided for @colorGroupBackgrounds.
  ///
  /// In ar, this message translates to:
  /// **'الخلفيات والأسطح'**
  String get colorGroupBackgrounds;

  /// No description provided for @colorGroupText.
  ///
  /// In ar, this message translates to:
  /// **'النصوص'**
  String get colorGroupText;

  /// No description provided for @colorGroupIcons.
  ///
  /// In ar, this message translates to:
  /// **'الأيقونات'**
  String get colorGroupIcons;

  /// No description provided for @colorGroupBorders.
  ///
  /// In ar, this message translates to:
  /// **'الحدود والفواصل'**
  String get colorGroupBorders;

  /// No description provided for @colorGroupOnColors.
  ///
  /// In ar, this message translates to:
  /// **'ألوان فوق الأساسي'**
  String get colorGroupOnColors;

  /// No description provided for @colorGroupState.
  ///
  /// In ar, this message translates to:
  /// **'الحالات والمشترك'**
  String get colorGroupState;

  /// No description provided for @sheetSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get sheetSave;

  /// No description provided for @marqueeSection.
  ///
  /// In ar, this message translates to:
  /// **'نص متحرك'**
  String get marqueeSection;

  /// No description provided for @marqueeDemo.
  ///
  /// In ar, this message translates to:
  /// **'هذا نص تجريبي طويل يتحرك أفقياً عندما يتجاوز العرض المتاح له في الشاشة'**
  String get marqueeDemo;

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

  /// No description provided for @stateStep1.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الأولى للتجربة'**
  String get stateStep1;

  /// No description provided for @stateStep2.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الثانية للتجربة'**
  String get stateStep2;

  /// No description provided for @stateStep3.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة الثالثة للتجربة'**
  String get stateStep3;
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
