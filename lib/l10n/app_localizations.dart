import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In km, this message translates to:
  /// **'SalonBookingKH'**
  String get appTitle;

  /// No description provided for @greetingHello.
  ///
  /// In km, this message translates to:
  /// **'សួស្តី'**
  String get greetingHello;

  /// No description provided for @navHome.
  ///
  /// In km, this message translates to:
  /// **'ទំព័រដើម'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរក'**
  String get navExplore;

  /// No description provided for @navBookings.
  ///
  /// In km, this message translates to:
  /// **'ការកក់'**
  String get navBookings;

  /// No description provided for @navProfile.
  ///
  /// In km, this message translates to:
  /// **'គណនី'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In km, this message translates to:
  /// **'ផ្ទាំងគ្រប់គ្រង'**
  String get navDashboard;

  /// No description provided for @navServices.
  ///
  /// In km, this message translates to:
  /// **'សេវាកម្ម'**
  String get navServices;

  /// No description provided for @navSettings.
  ///
  /// In km, this message translates to:
  /// **'ការកំណត់'**
  String get navSettings;

  /// No description provided for @navApprovals.
  ///
  /// In km, this message translates to:
  /// **'អនុម័ត'**
  String get navApprovals;

  /// No description provided for @navSalons.
  ///
  /// In km, this message translates to:
  /// **'ហាង'**
  String get navSalons;

  /// No description provided for @navUsers.
  ///
  /// In km, this message translates to:
  /// **'អ្នកប្រើប្រាស់'**
  String get navUsers;

  /// No description provided for @navReports.
  ///
  /// In km, this message translates to:
  /// **'របាយការណ៍'**
  String get navReports;

  /// No description provided for @statusPending.
  ///
  /// In km, this message translates to:
  /// **'កំពុងរង់ចាំ'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In km, this message translates to:
  /// **'បានបញ្ជាក់'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In km, this message translates to:
  /// **'បានបញ្ចប់'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In km, this message translates to:
  /// **'បានបោះបង់'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In km, this message translates to:
  /// **'មិនបានមក'**
  String get statusNoShow;

  /// No description provided for @paymentUnpaid.
  ///
  /// In km, this message translates to:
  /// **'មិនទាន់បង់ប្រាក់'**
  String get paymentUnpaid;

  /// No description provided for @paymentPendingVerification.
  ///
  /// In km, this message translates to:
  /// **'កំពុងផ្ទៀងផ្ទាត់ការបង់ប្រាក់'**
  String get paymentPendingVerification;

  /// No description provided for @paymentPaid.
  ///
  /// In km, this message translates to:
  /// **'បានបង់ប្រាក់រួច'**
  String get paymentPaid;

  /// No description provided for @paymentRefunded.
  ///
  /// In km, this message translates to:
  /// **'បានសងប្រាក់វិញ'**
  String get paymentRefunded;

  /// No description provided for @btnBookNow.
  ///
  /// In km, this message translates to:
  /// **'កក់ឥឡូវនេះ'**
  String get btnBookNow;

  /// No description provided for @btnConfirm.
  ///
  /// In km, this message translates to:
  /// **'បញ្ជាក់'**
  String get btnConfirm;

  /// No description provided for @btnCancel.
  ///
  /// In km, this message translates to:
  /// **'បោះបង់'**
  String get btnCancel;

  /// No description provided for @btnSave.
  ///
  /// In km, this message translates to:
  /// **'រក្សាទុក'**
  String get btnSave;

  /// No description provided for @btnContinue.
  ///
  /// In km, this message translates to:
  /// **'បន្ត'**
  String get btnContinue;

  /// No description provided for @btnLogin.
  ///
  /// In km, this message translates to:
  /// **'ចូលគណនី'**
  String get btnLogin;

  /// No description provided for @btnRegister.
  ///
  /// In km, this message translates to:
  /// **'បង្កើតគណនី'**
  String get btnRegister;

  /// No description provided for @btnBack.
  ///
  /// In km, this message translates to:
  /// **'ត្រឡប់ក្រោយ'**
  String get btnBack;

  /// No description provided for @btnApply.
  ///
  /// In km, this message translates to:
  /// **'អនុវត្ត'**
  String get btnApply;

  /// No description provided for @btnReset.
  ///
  /// In km, this message translates to:
  /// **'កំណត់ឡើងវិញ'**
  String get btnReset;

  /// No description provided for @btnPayWithKhqr.
  ///
  /// In km, this message translates to:
  /// **'បង់ប្រាក់តាម KHQR'**
  String get btnPayWithKhqr;

  /// No description provided for @btnOpenBakong.
  ///
  /// In km, this message translates to:
  /// **'បើក Bakong'**
  String get btnOpenBakong;

  /// No description provided for @btnOpenAba.
  ///
  /// In km, this message translates to:
  /// **'បើក ABA Mobile'**
  String get btnOpenAba;

  /// No description provided for @btnConfirmPayment.
  ///
  /// In km, this message translates to:
  /// **'បញ្ជាក់ថាបានបង់ប្រាក់'**
  String get btnConfirmPayment;

  /// No description provided for @labelLanguage.
  ///
  /// In km, this message translates to:
  /// **'ភាសា'**
  String get labelLanguage;

  /// No description provided for @langKhmer.
  ///
  /// In km, this message translates to:
  /// **'ខ្មែរ'**
  String get langKhmer;

  /// No description provided for @langEnglish.
  ///
  /// In km, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @labelTotal.
  ///
  /// In km, this message translates to:
  /// **'សរុប'**
  String get labelTotal;

  /// No description provided for @labelDurationMinutes.
  ///
  /// In km, this message translates to:
  /// **'{minutes} នាទី'**
  String labelDurationMinutes(int minutes);

  /// No description provided for @labelSearchSalon.
  ///
  /// In km, this message translates to:
  /// **'ស្វែងរកហាងកាត់សក់ ឬសេវាកម្ម...'**
  String get labelSearchSalon;

  /// No description provided for @labelNoBookingsYet.
  ///
  /// In km, this message translates to:
  /// **'មិនទាន់មានការកក់នៅឡើយទេ'**
  String get labelNoBookingsYet;

  /// No description provided for @labelDebugRoleSwitcher.
  ///
  /// In km, this message translates to:
  /// **'ប្តូរតួនាទីសាកល្បង (Debug)'**
  String get labelDebugRoleSwitcher;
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
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
