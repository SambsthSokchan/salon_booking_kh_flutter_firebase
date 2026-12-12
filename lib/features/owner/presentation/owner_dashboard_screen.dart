import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final ownerBookings =
        data.bookings.where((b) => b.salonId == salon.id).toList();
    final todayRevenue = ownerBookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.totalUsd);
    final pendingCount =
        ownerBookings.where((b) => b.status == BookingStatus.pending).length;
    final unreadNotifCount = data.notifications.where((n) => !n.isRead).length;
    final unreadChatCount = data.chatThreads
        .where((t) => t.salonId == salon.id && t.unreadCount > 0)
        .length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(appDataProvider.notifier).refreshFromFirestore(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(salon.nameKm, style: AppTypography.headlineLarge),
                        const SizedBox(height: 2),
                        Text(
                          '${salon.district}, ភ្នំពេញ',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => context.push('/owner/messages'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceContainer,
                          side: const BorderSide(color: AppColors.outline),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 19,
                        ),
                      ),
                      if (unreadChatCount > 0)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => context.push('/owner/notifications'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceContainer,
                          side: const BorderSide(color: AppColors.outline),
                        ),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          size: 19,
                        ),
                      ),
                      if (unreadNotifCount > 0)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.only(left: 10, right: 4),
                  decoration: BoxDecoration(
                    color: salon.isOpenNow
                        ? AppColors.primarySoft
                        : AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    border: Border.all(
                      color: salon.isOpenNow
                          ? AppColors.primarySoft
                          : AppColors.outline,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        salon.isOpenNow ? 'បើក' : 'បិទ',
                        style: AppTypography.labelSmall.copyWith(
                          color: salon.isOpenNow
                              ? AppColors.onPrimarySoft
                              : AppColors.onSurfaceMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Transform.scale(
                        scale: 0.78,
                        child: Switch(
                          value: salon.isOpenNow,
                          activeThumbColor: AppColors.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          onChanged: (v) {
                            ref
                                .read(appDataProvider.notifier)
                                .updateSalonProfile(
                                  salon.copyWith(isOpenNow: v),
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    title: 'ការកក់ថ្ងៃនេះ',
                    value: '${ownerBookings.length}',
                    subtitle: '',
                    onTap: () => context.go('/owner/bookings'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: 'សំណើរង់ចាំ',
                    value: '$pendingCount',
                    subtitle: '',
                    onTap: () => context.go('/owner/bookings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    title: 'ចំណូលថ្ងៃនេះ',
                    value: CurrencyFormatter.formatUsd(todayRevenue),
                    subtitle: CurrencyFormatter.formatKhr(todayRevenue),
                    onTap: () => context.push('/owner/analytics'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: 'ពិន្ទុវាយតម្លៃ',
                    value: '${salon.rating.toStringAsFixed(1)} ★',
                    subtitle: '',
                    onTap: () => context.push('/owner/reviews'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppPillButton(
                    label: '+ បន្ថែមសេវាកម្ម',
                    onPressed: () => context.push('/owner/services/edit'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.calendar_today_outlined,
                    label: 'កាលវិភាគបុគ្គលិក',
                    onTap: () => context.push('/owner/schedule'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.bar_chart_rounded,
                    label: 'ប្រាក់ចំណូល',
                    onTap: () => context.push('/owner/analytics'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.access_time_rounded,
                    label: 'ម៉ោងធ្វើការ',
                    onTap: () => context.push('/owner/settings/hours'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('សំណើរង់ចាំ', style: AppTypography.titleLarge),
                TextButton(
                  onPressed: () => context.go('/owner/bookings'),
                  child: Text(
                    'មើលទាំងអស់',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.accentText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...ownerBookings.take(4).map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => context.push('/owner/bookings/${b.id}'),
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                              Text(
                                b.displayCustomerName,
                                style: AppTypography.titleMedium,
                              ),
                              Text(
                                '${b.serviceNameKm} • ${b.timeSlot}',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        BookingStatusBadge(status: b.status),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusCard),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppColors.radiusCard),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.bodySmall),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.mono(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.accentText,
              ),
            ),
            Text(subtitle, style: AppTypography.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusPill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppColors.radiusPill),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accentText, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
