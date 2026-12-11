import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/dispute.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminDisputeCaseReviewScreen extends ConsumerWidget {
  const AdminDisputeCaseReviewScreen({super.key, required this.disputeId});

  final String disputeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disputes = ref.watch(appDataProvider).disputes;
    final dispute = disputes.firstWhere(
      (d) => d.id == disputeId,
      orElse: () => disputes.first,
    );

    final statusLabel = switch (dispute.status) {
      DisputeStatus.open => 'កំពុងបើក',
      DisputeStatus.underReview => 'កំពុងពិនិត្យ',
      DisputeStatus.resolved => 'បានដោះស្រាយ',
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ពិនិត្យករណីវិវាទ'),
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
                      dispute.bookingCode,
                      style: AppTypography.mono(color: AppColors.accentText),
                    ),
                    Text(statusLabel, style: AppTypography.labelMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Text(dispute.salonNameKm, style: AppTypography.titleLarge),
                Text('អតិថិជន: ${dispute.customerName}',
                    style: AppTypography.bodySmall),
                const Divider(height: 22),
                Text(dispute.reasonKm, style: AppTypography.bodyMedium),
                const SizedBox(height: 10),
                Text(
                  'ទឹកប្រាក់ពាក់ព័ន្ធ: ${CurrencyFormatter.formatDual(dispute.amountUsd)}',
                  style: AppTypography.mono(
                    fontSize: 15,
                    color: AppColors.accentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppPillButton(
            label: 'ដោះស្រាយ & សងប្រាក់វិញ',
            onPressed: dispute.status == DisputeStatus.resolved
                ? null
                : () {
                    ref
                        .read(appDataProvider.notifier)
                        .resolveDispute(dispute.id, DisputeStatus.resolved);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បានដោះស្រាយករណីវិវាទដោយជោគជ័យ!'),
                      ),
                    );
                  },
          ),
        ],
      ),
    );
  }
}
