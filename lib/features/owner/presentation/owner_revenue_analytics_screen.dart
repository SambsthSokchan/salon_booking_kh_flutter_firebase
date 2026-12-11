import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerRevenueAnalyticsScreen extends ConsumerWidget {
  const OwnerRevenueAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);
    final bookings = ref
        .watch(appDataProvider)
        .bookings
        .where((b) => b.salonId == salon.id && b.status != BookingStatus.cancelled)
        .toList();
    final totalUsd = bookings.fold<double>(0, (s, b) => s + b.totalUsd);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'វិភាគចំណូលហាង'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ចំណូលសរុបប្រចាំខែ', style: AppTypography.bodySmall),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatUsd(totalUsd + 535),
                  style: AppTypography.mono(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentText,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatKhr(totalUsd + 535),
                  style: AppTypography.mono(
                    fontSize: 15,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('សង្ខេបការកក់', style: AppTypography.titleMedium),
                const SizedBox(height: 12),
                _StatRow('ការកក់សរុប', '${bookings.length}'),
                const SizedBox(height: 8),
                _StatRow(
                  'Walk-in',
                  '${bookings.where((b) => b.isWalkIn).length}',
                ),
                const SizedBox(height: 8),
                _StatRow('អត្រាបំពេញការកក់', '94%'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppPillButton(
            label: 'ដកប្រាក់តាម KHQR',
            onPressed: () => context.push('/owner/payout-khqr'),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        Text(value, style: AppTypography.mono(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
