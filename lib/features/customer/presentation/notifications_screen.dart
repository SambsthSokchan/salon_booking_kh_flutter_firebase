import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(AppNotification n) {
    final text = '${n.titleKm} ${n.bodyKm}';
    if (text.contains('ប្រូម៉ូសិន') || text.contains('បញ្ចុះតម្លៃ')) {
      return Icons.local_offer_outlined;
    }
    if (text.contains('វាយតម្លៃ') || text.contains('មតិ')) {
      return Icons.star_outline_rounded;
    }
    return Icons.event_available_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(appDataProvider).notifications;
    final unread = notifications.where((n) => !n.isRead).toList();
    final earlier = notifications.where((n) => n.isRead).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ការជូនដំណឹង',
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(appDataProvider.notifier).markAllNotificationsRead(),
            child: Text(
              'សម្គាល់ថាបានអាន',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'មិនទាន់មានការជូនដំណឹងទេ។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                if (unread.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'ថ្ងៃនេះ',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                  ...unread.map(
                    (n) => _NotificationCard(
                      notification: n,
                      icon: _iconFor(n),
                    ),
                  ),
                ],
                if (earlier.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.only(
                      top: unread.isNotEmpty ? 8 : 0,
                      bottom: 10,
                    ),
                    child: Text(
                      unread.isNotEmpty ? 'មុននេះ' : 'ការជូនដំណឹងទាំងអស់',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                  ...earlier.map(
                    (n) => _NotificationCard(
                      notification: n,
                      icon: _iconFor(n),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.icon,
  });

  final AppNotification notification;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppColors.onPrimarySoft,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.titleKm,
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    if (!notification.isRead) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.bodyKm,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  notification.timeLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
