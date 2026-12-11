import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class SalonReviewsScreen extends ConsumerWidget {
  const SalonReviewsScreen({super.key, required this.salonId});

  final String salonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salon = data.salons.firstWhere(
      (s) => s.id == salonId,
      orElse: () => data.salons.first,
    );
    final reviews = data.reviews.where((r) => r.salonId == salon.id).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'មតិយោបល់អតិថិជន'),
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
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salon.rating.toStringAsFixed(1),
                      style: AppTypography.displayLarge,
                    ),
                    Text(
                      '${salon.reviewCount} មតិយោបល់',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(salon.nameKm, style: AppTypography.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(
                          5,
                          (_) => const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Color(0xFFE5A00D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'មិនទាន់មានមតិយោបល់សម្រាប់ហាងនេះទេ។',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            )
          else
            ...reviews.map(
              (rev) => Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                        Text(rev.customerName, style: AppTypography.titleMedium),
                        Text(rev.dateLabel, style: AppTypography.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xFFE5A00D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${rev.rating} • ${rev.serviceNameKm}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(rev.commentKm, style: AppTypography.bodyMedium),
                    if (rev.ownerReplyKm != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusDefault),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ការឆ្លើយតបពីម្ចាស់ហាង',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(rev.ownerReplyKm!,
                                style: AppTypography.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
