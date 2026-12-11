import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class LoyaltyRewardsScreen extends ConsumerWidget {
  const LoyaltyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(authStateProvider)?.loyaltyPoints ?? 420;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ពិន្ទុសន្សំ និងរង្វាន់'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primarySoft, Color(0xFFFDF0F3)],
              ),
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              children: [
                Text('ពិន្ទុបច្ចុប្បន្នរបស់អ្នក', style: AppTypography.bodyMedium),
                const SizedBox(height: 6),
                Text(
                  '$points pts',
                  style: AppTypography.mono(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'កម្រិតសមាជិក: Rose Gold',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.onPrimarySoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('ប្តូររង្វាន់ពិសេស', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          _RewardCard(
            title: 'ប័ណ្ណបញ្ចុះតម្លៃ \$5',
            pointsCost: 200,
            onRedeem: () => context.push('/customer/vouchers'),
          ),
          const SizedBox(height: 10),
          _RewardCard(
            title: 'កក់សក់ និងផ្លុំម៉ូដឥតគិតថ្លៃ',
            pointsCost: 400,
            onRedeem: () => context.push('/customer/vouchers'),
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.title,
    required this.pointsCost,
    required this.onRedeem,
  });

  final String title;
  final int pointsCost;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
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
                Text(title, style: AppTypography.titleMedium),
                Text('$pointsCost pts', style: AppTypography.bodySmall),
              ],
            ),
          ),
          AppPillButton(
            label: 'ប្តូរយក',
            expanded: false,
            variant: AppPillButtonVariant.soft,
            onPressed: onRedeem,
          ),
        ],
      ),
    );
  }
}
