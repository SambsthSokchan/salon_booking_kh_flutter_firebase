import 'package:intl/intl.dart';

/// Dual-currency formatting utilities for SalonBookingKH ($1 = 4,000៛).
abstract final class CurrencyFormatter {
  static const int khrRate = 4000;

  static int toKhr(double usd) => (usd * khrRate).round();

  static String formatUsd(double usd) {
    final hasDecimals = (usd * 100).round() % 100 != 0;
    return hasDecimals
        ? '\$${usd.toStringAsFixed(2)}'
        : '\$${usd.toStringAsFixed(0)}';
  }

  static String formatKhr(double usd) {
    final khr = toKhr(usd);
    final formatted = NumberFormat('#,###', 'en_US').format(khr);
    return '$formatted៛';
  }

  /// Returns dual currency display, e.g. "$15.00 (60,000៛)" or "$15 • 60,000៛".
  static String formatDual(double usd, {String separator = ' • '}) {
    return '${formatUsd(usd)}$separator${formatKhr(usd)}';
  }
}
