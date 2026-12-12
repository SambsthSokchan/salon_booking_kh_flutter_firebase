import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class ManageBookingsScreen extends ConsumerStatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  ConsumerState<ManageBookingsScreen> createState() =>
      _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends ConsumerState<ManageBookingsScreen> {
  BookingStatus _statusFilter = BookingStatus.pending;

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final allSalonBookings = ref
        .watch(appDataProvider)
        .bookings
        .where((b) => b.salonId == salon.id)
        .toList();
    final pendingCount = allSalonBookings
        .where((b) => b.status == BookingStatus.pending)
        .length;
    final bookings = allSalonBookings
        .where((b) => b.status == _statusFilter)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('គ្រប់គ្រងការកក់', style: AppTypography.headlineLarge),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusPill),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Text(
                          'ថ្ងៃនេះ, ${allSalonBookings.length} គូ',
                          style: AppTypography.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppPillButton(
                    label: '+ កក់ផ្ទាល់',
                    expanded: false,
                    onPressed: () => context.push('/owner/bookings/walk-in'),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  (BookingStatus.pending, 'រង់ចាំ ($pendingCount)'),
                  (BookingStatus.confirmed, 'បានបញ្ជាក់'),
                  (BookingStatus.completed, 'បានបញ្ចប់'),
                  (BookingStatus.cancelled, 'បានបោះបង់'),
                ].map((item) {
                  final selected = _statusFilter == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Material(
                      color: selected
                          ? AppColors.primarySoft
                          : AppColors.surfaceContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        side: BorderSide(
                          color: selected
                              ? AppColors.primarySoft
                              : AppColors.outline,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => setState(() => _statusFilter = item.$1),
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Text(
                            item.$2,
                            style: AppTypography.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.onPrimarySoft
                                  : AppColors.onSurface,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: bookings.isEmpty
                  ? Center(
                      child: Text(
                        'មិនមានការកក់នៅក្នុងផ្នែកនេះទេ។',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final b = bookings[i];
                        return Material(
                          color: AppColors.surfaceContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusCard),
                            side: const BorderSide(color: AppColors.outline),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push('/owner/bookings/${b.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              b.displayCustomerName,
                                              style: AppTypography.titleLarge,
                                            ),
                                            if (b.displayCustomerPhone
                                                .isNotEmpty)
                                              Text(
                                                b.displayCustomerPhone,
                                                style: AppTypography.bodySmall
                                                    .copyWith(
                                                  color:
                                                      AppColors.onSurfaceMuted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            CurrencyFormatter.formatUsd(
                                              b.totalUsd,
                                            ),
                                            style: AppTypography.mono(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.accentText,
                                            ),
                                          ),
                                          Text(
                                            '(${CurrencyFormatter.formatKhr(b.totalUsd)})',
                                            style: AppTypography.mono(
                                              fontSize: 11,
                                              color: AppColors.onSurfaceMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${b.serviceNameKm} · ${b.durationMinutes} នាទី · ${b.timeSlot}',
                                    style: AppTypography.bodySmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'បុគ្គលិក៖ ${b.staffName ?? 'ជាងណាក៏បាន'}',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.onSurfaceMuted,
                                        ),
                                      ),
                                      if (b.status != BookingStatus.pending)
                                        BookingStatusBadge(status: b.status),
                                    ],
                                  ),
                                  if (b.status == BookingStatus.pending) ...[
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              ref
                                                  .read(appDataProvider.notifier)
                                                  .updateBookingStatus(
                                                    b.id,
                                                    BookingStatus.confirmed,
                                                  );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor:
                                                  AppColors.onPrimary,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppColors.radiusPill,
                                                ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                              ),
                                            ),
                                            child: const Text('ទទួលយក'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () {
                                              ref
                                                  .read(appDataProvider.notifier)
                                                  .updateBookingStatus(
                                                    b.id,
                                                    BookingStatus.cancelled,
                                                  );
                                            },
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  AppColors.onSurface,
                                              side: const BorderSide(
                                                color: AppColors.outline,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppColors.radiusPill,
                                                ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                              ),
                                            ),
                                            child: const Text('បដិសេធ'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
