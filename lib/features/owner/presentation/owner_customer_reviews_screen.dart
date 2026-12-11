import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerCustomerReviewsScreen extends ConsumerWidget {
  const OwnerCustomerReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);
    final reviews = ref
        .watch(appDataProvider)
        .reviews
        .where((r) => r.salonId == salon.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'មតិវាយតម្លៃអតិថិជន'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: reviews.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final r = reviews[i];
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
                    Text(r.customerName, style: AppTypography.titleMedium),
                    Text('★ ${r.rating}', style: AppTypography.labelMedium),
                  ],
                ),
                const SizedBox(height: 6),
                Text(r.commentKm, style: AppTypography.bodyMedium),
                const SizedBox(height: 10),
                if (r.ownerReplyKm != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius:
                          BorderRadius.circular(AppColors.radiusDefault),
                    ),
                    child: Text(
                      'ការឆ្លើយតបរបស់អ្នក: ${r.ownerReplyKm}',
                      style: AppTypography.bodySmall,
                    ),
                  )
                else
                  AppPillButton(
                    label: 'ឆ្លើយតប',
                    variant: AppPillButtonVariant.soft,
                    onPressed: () {
                      final ctrl = TextEditingController();
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('ឆ្លើយតបមតិអតិថិជន'),
                          content: TextField(
                            controller: ctrl,
                            decoration: const InputDecoration(
                              hintText: 'សរសេរការឆ្លើយតប...',
                            ),
                            maxLines: 3,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('បោះបង់'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                if (ctrl.text.trim().isNotEmpty) {
                                  ref
                                      .read(appDataProvider.notifier)
                                      .replyToReview(r.id, ctrl.text.trim());
                                }
                                Navigator.pop(ctx);
                              },
                              child: const Text('ផ្ញើ'),
                            ),
                          ],
                        ),
                      );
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
