import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerNotificationsScreen extends ConsumerWidget {
  const OwnerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(appDataProvider).notifications;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ការជូនដំណឹងម្ចាស់ហាង',
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(appDataProvider.notifier).markAllNotificationsRead(),
            child: Text(
              'អានទាំងអស់',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final n = notifications[i];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: n.isRead
                  ? AppColors.surfaceContainer
                  : AppColors.primarySoft.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(n.titleKm, style: AppTypography.titleMedium),
                    ),
                    Text(n.timeLabel, style: AppTypography.bodySmall),
                  ],
                ),
                const SizedBox(height: 6),
                Text(n.bodyKm, style: AppTypography.bodyMedium),
              ],
            ),
          );
        },
      ),
    );
  }
}
