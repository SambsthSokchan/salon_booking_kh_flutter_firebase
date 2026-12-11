import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class StaffDailyScheduleScreen extends ConsumerWidget {
  const StaffDailyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final staff = data.staff.where((s) => s.salonId == salon.id).toList();
    final bookings = data.bookings.where((b) => b.salonId == salon.id).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'កាលវិភាគប្រចាំថ្ងៃរបស់ជាង'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: staff.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final member = staff[i];
          final memberBookings =
              bookings.where((b) => b.staffId == member.id).toList();
          return Container(
            padding: const EdgeInsets.all(16),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member.name, style: AppTypography.titleMedium),
                        Text(member.roleKm, style: AppTypography.bodySmall),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                      ),
                      child: Text(
                        '${memberBookings.length} ការណាត់',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.onPrimarySoft,
                        ),
                      ),
                    ),
                  ],
                ),
                if (memberBookings.isNotEmpty) ...[
                  const Divider(height: 20),
                  ...memberBookings.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(b.timeSlot, style: AppTypography.mono()),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${b.displayCustomerName} • ${b.serviceNameKm}',
                              style: AppTypography.bodySmall,
                            ),
                          ),
                          BookingStatusBadge(status: b.status),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
