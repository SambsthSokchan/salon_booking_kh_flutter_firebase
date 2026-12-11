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

class OwnerBookingDetailScreen extends ConsumerWidget {
  const OwnerBookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(appDataProvider).bookings;
    final b = bookings.firstWhere(
      (item) => item.id == bookingId,
      orElse: () => bookings.first,
    );

    void setStatus(BookingStatus status) {
      ref.read(appDataProvider.notifier).updateBookingStatus(b.id, status);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('បានធ្វើបច្ចុប្បន្នភាពស្ថានភាពការកក់!')),
      );
    }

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
                      b.code,
                      style: AppTypography.mono(
                        fontSize: 18,
                        color: AppColors.accentText,
                      ),
                    ),
                    BookingStatusBadge(status: b.status),
                  ],
                ),
                const SizedBox(height: 12),
                Text(b.displayCustomerName, style: AppTypography.titleLarge),
                if (b.displayCustomerPhone.isNotEmpty)
                  Text(b.displayCustomerPhone, style: AppTypography.bodySmall),
                const Divider(height: 22),
                Text('សេវាកម្ម: ${b.serviceNameKm}',
                    style: AppTypography.bodyMedium),
                const SizedBox(height: 4),
                Text('ម៉ោងណាត់: ${b.timeSlot} (${b.durationMinutes} នាទី)',
                    style: AppTypography.bodyMedium),
                const SizedBox(height: 8),
                Text(
                  'សរុប: ${CurrencyFormatter.formatDual(b.totalUsd)}',
                  style: AppTypography.mono(
                    fontSize: 16,
                    color: AppColors.accentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('សកម្មភាពគ្រប់គ្រង', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          AppPillButton(
            label: 'បញ្ជាក់ការកក់ (Confirm)',
            onPressed: b.status == BookingStatus.confirmed
                ? null
                : () => setStatus(BookingStatus.confirmed),
          ),
          const SizedBox(height: 10),
          AppPillButton(
            label: 'បានបញ្ចប់សេវាកម្ម (Complete)',
            variant: AppPillButtonVariant.soft,
            onPressed: b.status == BookingStatus.completed
                ? null
                : () => setStatus(BookingStatus.completed),
          ),
          const SizedBox(height: 10),
          AppPillButton(
            label: 'អតិថិជនមិនបានមក (Mark No-Show)',
            variant: AppPillButtonVariant.outlined,
            onPressed: () => setStatus(BookingStatus.noShow),
          ),
          const SizedBox(height: 10),
          AppPillButton(
            label: 'បោះបង់ការកក់ (Cancel)',
            variant: AppPillButtonVariant.danger,
            onPressed: () {
              setStatus(BookingStatus.cancelled);
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}
