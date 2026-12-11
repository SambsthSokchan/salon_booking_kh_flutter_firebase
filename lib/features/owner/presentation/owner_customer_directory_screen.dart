import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerCustomerDirectoryScreen extends ConsumerWidget {
  const OwnerCustomerDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);
    final bookings = ref
        .watch(appDataProvider)
        .bookings
        .where((b) => b.salonId == salon.id)
        .toList();

    final seen = <String>{};
    final customers = bookings.where((b) => seen.add(b.displayCustomerName)).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បញ្ជីអតិថិជន'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: customers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final b = customers[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primarySoft,
                  child: Icon(Icons.person_rounded, color: AppColors.onPrimarySoft),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.displayCustomerName,
                          style: AppTypography.titleMedium),
                      Text(
                        b.displayCustomerPhone.isEmpty
                            ? 'អតិថិជនតាមកម្មវិធី'
                            : b.displayCustomerPhone,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(b.serviceNameKm, style: AppTypography.labelSmall),
              ],
            ),
          );
        },
      ),
    );
  }
}
