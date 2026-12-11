// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SalonBookingKH';

  @override
  String get greetingHello => 'Hello';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navServices => 'Services';

  @override
  String get navSettings => 'Settings';

  @override
  String get navApprovals => 'Approvals';

  @override
  String get navSalons => 'Salons';

  @override
  String get navUsers => 'Users';

  @override
  String get navReports => 'Reports';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'No-Show';

  @override
  String get paymentUnpaid => 'Unpaid';

  @override
  String get paymentPendingVerification => 'Pending Verification';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentRefunded => 'Refunded';

  @override
  String get btnBookNow => 'Book Now';

  @override
  String get btnConfirm => 'Confirm';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnSave => 'Save';

  @override
  String get btnContinue => 'Continue';

  @override
  String get btnLogin => 'Sign In';

  @override
  String get btnRegister => 'Create Account';

  @override
  String get btnBack => 'Back';

  @override
  String get btnApply => 'Apply';

  @override
  String get btnReset => 'Reset';

  @override
  String get btnPayWithKhqr => 'Pay with KHQR';

  @override
  String get btnOpenBakong => 'Open Bakong';

  @override
  String get btnOpenAba => 'Open ABA Mobile';

  @override
  String get btnConfirmPayment => 'I Have Paid';

  @override
  String get labelLanguage => 'Language';

  @override
  String get langKhmer => 'ខ្មែរ';

  @override
  String get langEnglish => 'English';

  @override
  String get labelTotal => 'Total';

  @override
  String labelDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get labelSearchSalon => 'Search salons or services...';

  @override
  String get labelNoBookingsYet => 'No bookings yet';

  @override
  String get labelDebugRoleSwitcher => 'Debug Role Switcher';
}
