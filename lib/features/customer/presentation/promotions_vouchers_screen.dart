import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class PromotionsVouchersScreen extends ConsumerWidget {
  const PromotionsVouchersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(appDataProvider).promotions;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ប្រូម៉ូសិន និងប័ណ្ណបញ្ចុះតម្លៃ'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: promos.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final p = promos[i];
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
                  children: [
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
                        p.code,
                        style: AppTypography.mono(
                          fontSize: 13,
                          color: AppColors.onPrimarySoft,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'ផុតកំណត់: ${p.validUntilLabel}',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(p.titleKm, style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'បញ្ចុះរហូតដល់ ${CurrencyFormatter.formatDual(p.maxDiscountUsd)}',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 12),
                AppPillButton(
                  label: 'ប្រើប័ណ្ណនេះ',
                  variant: AppPillButtonVariant.soft,
                  onPressed: () {
                    final draft = ref.read(bookingDraftProvider);
                    ref.read(bookingDraftProvider.notifier).state =
                        draft.copyWith(
                      voucherCode: p.code,
                      discountUsd: p.maxDiscountUsd,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('បានអនុវត្តកូដ ${p.code}!')),
                    );
                    context.go('/customer/explore');
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
