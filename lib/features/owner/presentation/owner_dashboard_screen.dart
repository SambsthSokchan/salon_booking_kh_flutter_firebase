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

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ផ្ទាំងគ្រប់គ្រងម្ចាស់ហាង',
                          style: AppTypography.bodySmall),
                      Text(salon.nameKm, style: AppTypography.headlineMedium),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.push('/owner/notifications'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainer,
                    side: const BorderSide(color: AppColors.outline),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => context.push('/owner/messages'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainer,
                    side: const BorderSide(color: AppColors.outline),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Revenue & Bookings KPI Row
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
                    title: 'ការកក់រង់ចាំ',
                    value: '$pendingCount',
                    subtitle: 'សរុប ${ownerBookings.length} ការកក់',
                    onTap: () => context.go('/owner/bookings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppPillButton(
              label: 'បន្ថែមការកក់ផ្ទាល់ (Walk-in)',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: () => context.push('/owner/bookings/walk-in'),
            ),
            const SizedBox(height: 18),
            Text('សកម្មភាពរហ័ស', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.3,
              children: [
                _QuickActionTile(
                  icon: Icons.calendar_view_day_rounded,
                  label: 'កាលវិភាគជាង',
                  onTap: () => context.push('/owner/schedule'),
                ),
                _QuickActionTile(
                  icon: Icons.qr_code_2_rounded,
                  label: 'ដកប្រាក់ KHQR',
                  onTap: () => context.push('/owner/payout-khqr'),
                ),
                _QuickActionTile(
                  icon: Icons.local_offer_outlined,
                  label: 'បង្កើតប្រូម៉ូសិន',
                  onTap: () => context.push('/owner/promotions/create'),
                ),
                _QuickActionTile(
                  icon: Icons.people_outline_rounded,
                  label: 'បញ្ជីអតិថិជន',
                  onTap: () => context.push('/owner/customers'),
                ),
                _QuickActionTile(
                  icon: Icons.reviews_outlined,
                  label: 'មតិវាយតម្លៃ',
                  onTap: () => context.push('/owner/reviews'),
                ),
                _QuickActionTile(
                  icon: Icons.bar_chart_rounded,
                  label: 'វិភាគចំណូល',
                  onTap: () => context.push('/owner/analytics'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ការកក់ថ្មីៗ', style: AppTypography.titleLarge),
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
      borderRadius: BorderRadius.circular(AppColors.radiusCard),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppColors.radiusCard),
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
