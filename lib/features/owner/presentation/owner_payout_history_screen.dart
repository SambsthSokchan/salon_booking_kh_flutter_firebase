import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/payout.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerPayoutHistoryScreen extends ConsumerWidget {
  const OwnerPayoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);
    final payouts = ref
        .watch(appDataProvider)
        .payouts
        .where((p) => p.salonId == salon.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ប្រវត្តិការដកប្រាក់'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: payouts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = payouts[i];
          final statusText = switch (p.status) {
            PayoutStatus.completed => 'បានផ្ទេររួច',
            PayoutStatus.processing => 'កំពុងដំណើរការ',
            PayoutStatus.pending => 'កំពុងរង់ចាំ',
          };
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.referenceCode,
                        style: AppTypography.mono(color: AppColors.accentText),
                      ),
                      Text('${p.destinationAccount} • ${p.dateLabel}',
                          style: AppTypography.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.formatDual(p.amountUsd),
                      style: AppTypography.mono(fontSize: 13),
                    ),
                    Text(statusText, style: AppTypography.labelSmall),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
