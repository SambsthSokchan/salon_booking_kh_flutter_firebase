import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/payout.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerPayoutHistoryScreen extends ConsumerWidget {
  const OwnerPayoutHistoryScreen({super.key});

  Future<void> _requestPayoutDialog(
    BuildContext context,
    WidgetRef ref,
    String salonId,
    String account,
    double availableUsd,
  ) async {
    final ctrl = TextEditingController(
      text: availableUsd > 0 ? availableUsd.toStringAsFixed(0) : '50',
    );
    final confirmed = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ស្នើសុំដកប្រាក់'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'ចំនួនទឹកប្រាក់ (USD)',
            prefixText: '\$ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(ctrl.text.trim());
              if (amt != null && amt > 0) Navigator.pop(ctx, amt);
            },
            child: const Text('ដកប្រាក់'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (confirmed != null && context.mounted) {
      ref.read(appDataProvider.notifier).requestPayout(
            salonId: salonId,
            amountUsd: confirmed,
            account: account,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('បានផ្ញើសំណើដកប្រាក់ទៅ ABA រួចរាល់!')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);
    final data = ref.watch(appDataProvider);
    final payouts = data.payouts.where((p) => p.salonId == salon.id).toList();
    final earnedUsd = data.bookings
        .where(
          (b) => b.salonId == salon.id && b.status == BookingStatus.completed,
        )
        .fold<double>(0, (s, b) => s + b.totalUsd);
    final withdrawnUsd = payouts.fold<double>(0, (s, p) => s + p.amountUsd);
    final availableUsd = (earnedUsd - withdrawnUsd).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ការដកប្រាក់',
        actions: [
          TextButton(
            onPressed: () => context.push('/owner/payout-khqr'),
            child: Text(
              'ព័ត៌មានធនាគារ',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ទឹកប្រាក់អាចដកបាន',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatUsd(availableUsd),
                  style: AppTypography.mono(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatKhr(availableUsd),
                  style: AppTypography.mono(
                    fontSize: 13,
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: () => _requestPayoutDialog(
                      context,
                      ref,
                      salon.id,
                      salon.khqrAccountId,
                      availableUsd,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Text(
                        'ដកប្រាក់ទៅ ABA',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.accentText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.accentText,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ធនាគារ ABA · ${salon.khqrAccountId}',
                    style: AppTypography.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  ),
                  child: Text(
                    'បានផ្ទៀងផ្ទាត់',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.onPrimarySoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('ប្រតិបត្តិការផ្ទេរថ្មីៗ', style: AppTypography.titleLarge),
          const SizedBox(height: 10),
          if (payouts.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                'មិនទាន់មានប្រតិបត្តិការដកប្រាក់នៅឡើយទេ។',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            )
          else
            ...payouts.map((p) {
              final statusText = switch (p.status) {
                PayoutStatus.completed => 'បានបញ្ចប់',
                PayoutStatus.processing => 'កំពុងដំណើរការ',
                PayoutStatus.pending => 'កំពុងរង់ចាំ',
              };
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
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
                          Text(p.dateLabel, style: AppTypography.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            'ធនាគារ ABA (${p.destinationAccount})',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatUsd(p.amountUsd),
                          style: AppTypography.mono(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusPill),
                          ),
                          child: Text(
                            statusText,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.onPrimarySoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
