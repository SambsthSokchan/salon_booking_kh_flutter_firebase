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

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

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

    final primaryActionLabel = switch (b.status) {
      BookingStatus.pending => 'ទទួលយកការកក់',
      BookingStatus.confirmed => 'ចុះវត្តមាន / បញ្ចប់',
      _ => 'បានបញ្ចប់សេវាកម្ម',
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ការកក់ ${b.code}',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: BookingStatusBadge(status: b.status),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    _initials(b.displayCustomerName),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.onPrimarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.displayCustomerName,
                        style: AppTypography.titleMedium,
                      ),
                      if (b.displayCustomerPhone.isNotEmpty)
                        Text(
                          b.displayCustomerPhone,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('ទូរស័ព្ទ៖ ${b.displayCustomerPhone}'),
                      ),
                    );
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primarySoft,
                  ),
                  icon: const Icon(
                    Icons.call_outlined,
                    size: 18,
                    color: AppColors.onPrimarySoft,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => context.push('/owner/messages'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                _OwnerBookingRow(
                  'សេវាកម្ម',
                  '${b.serviceNameKm} (${b.durationMinutes} នាទី)',
                ),
                const Divider(height: 22, color: AppColors.outline),
                _OwnerBookingRow(
                  'បុគ្គលិកទទួលបន្ទុក',
                  b.staffName ?? 'ជាងណាក៏បាន',
                ),
                const Divider(height: 22, color: AppColors.outline),
                _OwnerBookingRow(
                  'កាលបរិច្ឆេទ និងម៉ោង',
                  '${b.appointmentDate.day}/${b.appointmentDate.month}/${b.appointmentDate.year} · ${b.timeSlot}',
                ),
                const Divider(height: 22, color: AppColors.outline),
                _OwnerBookingRow(
                  'ការទូទាត់',
                  '${b.paymentMethod == PaymentMethod.khqr ? 'KHQR' : 'សាច់ប្រាក់'} · ${CurrencyFormatter.formatDual(b.totalUsd)}',
                  highlight: true,
                ),
              ],
            ),
          ),
          if (b.notes != null && b.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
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
                  Text(
                    'កំណត់ចំណាំរបស់អតិថិជន',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '«${b.notes}»',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: AppPillButton(
                  label: 'មិនបានមក',
                  variant: AppPillButtonVariant.outlined,
                  onPressed: () {
                    setStatus(BookingStatus.noShow);
                    context.pop();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppPillButton(
                  label: primaryActionLabel,
                  onPressed: b.status == BookingStatus.completed
                      ? null
                      : () {
                          final next = b.status == BookingStatus.pending
                              ? BookingStatus.confirmed
                              : BookingStatus.completed;
                          setStatus(next);
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerBookingRow extends StatelessWidget {
  const _OwnerBookingRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.bodyMedium.copyWith(
              color: highlight ? AppColors.accentText : AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
