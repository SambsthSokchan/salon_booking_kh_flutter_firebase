import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class LoyaltyRewardsScreen extends ConsumerWidget {
  const LoyaltyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final points = data.currentUser?.loyaltyPoints ?? 450;
    final completedCount = data.bookings
        .where((b) => !b.isWalkIn && b.status == BookingStatus.completed)
        .length;
    final stamps = (completedCount == 0 ? 3 : completedCount).clamp(0, 5);
    const targetPoints = 500;
    final remainingPoints = (targetPoints - points).clamp(0, targetPoints);
    final progress = (points / targetPoints).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'រង្វាន់របស់ខ្ញុំ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ពិន្ទុ SalonBooking',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$points ពិន្ទុ',
                  style: AppTypography.displayLarge.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppColors.primarySoft,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.accentText,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  remainingPoints > 0
                      ? 'ខ្វះ $remainingPoints ពិន្ទុទៀត ដើម្បីដោះសោប័ណ្ណ \$5 ឥតគិតថ្លៃ'
                      : 'អ្នកអាចដោះសោប័ណ្ណ \$5 ឥតគិតថ្លៃបានហើយ!',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
                Text('កាតត្រាទស្សនកិច្ច', style: AppTypography.titleLarge),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(5, (i) {
                    final filled = i < stamps;
                    return Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: filled
                            ? AppColors.primary
                            : AppColors.surfaceContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: filled
                              ? AppColors.primary
                              : AppColors.outline,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: filled
                            ? const Icon(
                                Icons.check_rounded,
                                size: 22,
                                color: AppColors.onPrimary,
                              )
                            : Text(
                                '${i + 1}',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),
                Text(
                  stamps < 5
                      ? 'កក់ ${5 - stamps} ដងទៀត ដើម្បីទទួលបានការបញ្ចុះតម្លៃ 25% គ្រប់សេវាកម្ម'
                      : 'អ្នកបានបំពេញកាតត្រា ៥ ដងហើយ! ទទួលបានបញ្ចុះតម្លៃ 25%',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('រង្វាន់ដែលអាចប្តូរបាន', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          _RewardCard(
            title: 'បញ្ចុះតម្លៃ \$5 គ្រប់ការកក់',
            pointsCost: 200,
            unlocked: points >= 200,
            onRedeem: () => context.push('/customer/vouchers'),
          ),
          const SizedBox(height: 10),
          _RewardCard(
            title: 'កក់សក់ និង ផ្លុំសក់ឥតគិតថ្លៃ',
            pointsCost: 800,
            unlocked: points >= 800,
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
    required this.unlocked,
    required this.onRedeem,
  });

  final String title;
  final int pointsCost;
  final bool unlocked;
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
                const SizedBox(height: 2),
                Text(
                  '$pointsCost ពិន្ទុ',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: unlocked ? AppColors.primary : AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
              side: BorderSide(
                color: unlocked ? AppColors.primary : AppColors.outline,
              ),
            ),
            child: InkWell(
              onTap: unlocked ? onRedeem : null,
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                child: Text(
                  unlocked ? 'ប្តូរយក' : 'ជាប់សោ',
                  style: AppTypography.labelMedium.copyWith(
                    color: unlocked
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
