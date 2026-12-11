import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class ManageBookingsScreen extends ConsumerStatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  ConsumerState<ManageBookingsScreen> createState() =>
      _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends ConsumerState<ManageBookingsScreen> {
  BookingStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final bookings = ref.watch(appDataProvider).bookings.where((b) {
      if (b.salonId != salon.id) return false;
      if (_statusFilter != null && b.status != _statusFilter) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        onPressed: () => context.push('/owner/bookings/walk-in'),
        icon: const Icon(Icons.add_rounded),
        label: Text('Walk-in', style: AppTypography.labelLarge),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text('គ្រប់គ្រងការកក់', style: AppTypography.headlineLarge),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('ទាំងអស់'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  ...[
                    (BookingStatus.pending, 'កំពុងរង់ចាំ'),
                    (BookingStatus.confirmed, 'បានបញ្ជាក់'),
                    (BookingStatus.completed, 'បានបញ្ចប់'),
                    (BookingStatus.noShow, 'មិនបានមក'),
                  ].map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _statusFilter == item.$1,
                        onSelected: (_) =>
                            setState(() => _statusFilter = item.$1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                itemCount: bookings.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final b = bookings[i];
                  return InkWell(
                    onTap: () => context.push('/owner/bookings/${b.id}'),
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusCard),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${b.code} ${b.isWalkIn ? '• Walk-in' : ''}',
                                style: AppTypography.mono(
                                  color: AppColors.accentText,
                                ),
                              ),
                              BookingStatusBadge(status: b.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            b.displayCustomerName,
                            style: AppTypography.titleMedium,
                          ),
                          Text(
                            '${b.serviceNameKm} • ${b.timeSlot}',
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            CurrencyFormatter.formatDual(b.totalUsd),
                            style: AppTypography.mono(fontSize: 13),
                          ),
                        ],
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
