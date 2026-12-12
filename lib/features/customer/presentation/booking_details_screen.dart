import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(appDataProvider).bookings;
    final booking = bookings.where((b) => b.id == bookingId).firstOrNull ??
        bookings.firstOrNull;
    if (booking == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'ព័ត៌មានលម្អិតការកក់'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final canModify = booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.confirmed;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ព័ត៌មានលម្អិតការកក់'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      booking.code,
                      style: AppTypography.mono(
                        fontSize: 18,
                        color: AppColors.accentText,
                      ),
                    ),
                    BookingStatusBadge(status: booking.status),
                  ],
                ),
                const SizedBox(height: 12),
                Text(booking.salonNameKm, style: AppTypography.titleLarge),
                const SizedBox(height: 4),
                Text(booking.serviceNameKm, style: AppTypography.bodyMedium),
                if (booking.staffName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'ជាង: ${booking.staffName}',
                    style: AppTypography.bodySmall,
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('កាលបរិច្ឆេទ និងម៉ោង', style: AppTypography.bodySmall),
                    Text(
                      '${booking.appointmentDate.day}/${booking.appointmentDate.month}/${booking.appointmentDate.year} • ${booking.timeSlot}',
                      style: AppTypography.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('តម្លៃសរុប', style: AppTypography.bodySmall),
                    Text(
                      CurrencyFormatter.formatDual(booking.totalUsd),
                      style: AppTypography.mono(
                        fontSize: 15,
                        color: AppColors.accentText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (canModify) ...[
            AppPillButton(
              label: 'ផ្លាស់ប្តូរម៉ោងណាត់',
              variant: AppPillButtonVariant.soft,
              onPressed: () =>
                  context.push('/customer/bookings/${booking.id}/reschedule'),
            ),
            const SizedBox(height: 10),
            AppPillButton(
              label: 'បោះបង់ការកក់',
              variant: AppPillButtonVariant.danger,
              onPressed: () {
                ref
                    .read(appDataProvider.notifier)
                    .updateBookingStatus(booking.id, BookingStatus.cancelled);
                context.pop();
              },
            ),
          ],
          if (booking.status == BookingStatus.completed) ...[
            AppPillButton(
              label: 'សរសេរមតិវាយតម្លៃ',
              onPressed: () =>
                  context.push('/customer/bookings/${booking.id}/review'),
            ),
          ],
          const SizedBox(height: 10),
          AppPillButton(
            label: 'ជជែកជាមួយហាង',
            variant: AppPillButtonVariant.outlined,
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () {
              final tid = ref
                  .read(appDataProvider.notifier)
                  .ensureChatThread(booking.salonId);
              context.push('/customer/messages/$tid');
            },
          ),
        ],
      ),
    );
  }
}
