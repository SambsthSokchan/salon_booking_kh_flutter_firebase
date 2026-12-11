// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appTitle => 'SalonBookingKH';

  @override
  String get greetingHello => 'សួស្តី';

  @override
  String get navHome => 'ទំព័រដើម';

  @override
  String get navExplore => 'ស្វែងរក';

  @override
  String get navBookings => 'ការកក់';

  @override
  String get navProfile => 'គណនី';

  @override
  String get navDashboard => 'ផ្ទាំងគ្រប់គ្រង';

  @override
  String get navServices => 'សេវាកម្ម';

  @override
  String get navSettings => 'ការកំណត់';

  @override
  String get navApprovals => 'អនុម័ត';

  @override
  String get navSalons => 'ហាង';

  @override
  String get navUsers => 'អ្នកប្រើប្រាស់';

  @override
  String get navReports => 'របាយការណ៍';

  @override
  String get statusPending => 'កំពុងរង់ចាំ';

  @override
  String get statusConfirmed => 'បានបញ្ជាក់';

  @override
  String get statusCompleted => 'បានបញ្ចប់';

  @override
  String get statusCancelled => 'បានបោះបង់';

  @override
  String get statusNoShow => 'មិនបានមក';

  @override
  String get paymentUnpaid => 'មិនទាន់បង់ប្រាក់';

  @override
  String get paymentPendingVerification => 'កំពុងផ្ទៀងផ្ទាត់ការបង់ប្រាក់';

  @override
  String get paymentPaid => 'បានបង់ប្រាក់រួច';

  @override
  String get paymentRefunded => 'បានសងប្រាក់វិញ';

  @override
  String get btnBookNow => 'កក់ឥឡូវនេះ';

  @override
  String get btnConfirm => 'បញ្ជាក់';

  @override
  String get btnCancel => 'បោះបង់';

  @override
  String get btnSave => 'រក្សាទុក';

  @override
  String get btnContinue => 'បន្ត';

  @override
  String get btnLogin => 'ចូលគណនី';

  @override
  String get btnRegister => 'បង្កើតគណនី';

  @override
  String get btnBack => 'ត្រឡប់ក្រោយ';

  @override
  String get btnApply => 'អនុវត្ត';

  @override
  String get btnReset => 'កំណត់ឡើងវិញ';

  @override
  String get btnPayWithKhqr => 'បង់ប្រាក់តាម KHQR';

  @override
  String get btnOpenBakong => 'បើក Bakong';

  @override
  String get btnOpenAba => 'បើក ABA Mobile';

  @override
  String get btnConfirmPayment => 'បញ្ជាក់ថាបានបង់ប្រាក់';

  @override
  String get labelLanguage => 'ភាសា';

  @override
  String get langKhmer => 'ខ្មែរ';

  @override
  String get langEnglish => 'English';

  @override
  String get labelTotal => 'សរុប';

  @override
  String labelDurationMinutes(int minutes) {
    return '$minutes នាទី';
  }

  @override
  String get labelSearchSalon => 'ស្វែងរកហាងកាត់សក់ ឬសេវាកម្ម...';

  @override
  String get labelNoBookingsYet => 'មិនទាន់មានការកក់នៅឡើយទេ';

  @override
  String get labelDebugRoleSwitcher => 'ប្តូរតួនាទីសាកល្បង (Debug)';
}
