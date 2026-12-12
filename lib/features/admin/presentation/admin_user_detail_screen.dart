import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/app_user.dart';
import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminUserDetailScreen extends ConsumerWidget {
  const AdminUserDetailScreen({super.key, required this.userId});

  final String userId;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  String _roleLabel(UserRole role) {
    return switch (role) {
      UserRole.customer => 'អតិថិជន',
      UserRole.owner => 'ម្ចាស់ហាង',
      UserRole.admin => 'Admin',
    };
  }

  String _statusLabel(BookingStatus status) {
    return switch (status) {
      BookingStatus.pending => 'កំពុងរង់ចាំ',
      BookingStatus.confirmed => 'បានបញ្ជាក់',
      BookingStatus.completed => 'បានបញ្ចប់',
      BookingStatus.cancelled => 'បានបោះបង់',
      BookingStatus.noShow => 'មិនបានមក',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final user = data.users.firstWhere(
      (u) => u.id == userId,
      orElse: () => data.users.first,
    );
    final userBookings =
        data.bookings.where((b) => b.customerId == user.id).toList();
    final cancelledCount = userBookings
        .where((b) => b.status == BookingStatus.cancelled)
        .length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ប្រវត្តិរូបអ្នកប្រើប្រាស់'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    _initials(user.name),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.onPrimarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppTypography.titleLarge),
                      const SizedBox(height: 2),
                      if (user.phone.isNotEmpty)
                        Text(
                          user.phone,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      if (user.email.isNotEmpty)
                        Text(
                          user.email,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  ),
                  child: Text(
                    _roleLabel(user.role),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.onPrimarySoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.isActive ? 'សកម្ម' : 'ត្រូវបានផ្អាក',
            style: AppTypography.labelMedium.copyWith(
              color: user.isActive ? AppColors.accentText : AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _UserKpiCard(
                  label: 'ការកក់សរុប',
                  value: '${userBookings.length}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UserKpiCard(
                  label: 'ការលុបចោល',
                  value: '$cancelledCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                Text('សកម្មភាពថ្មីៗ', style: AppTypography.titleLarge),
                const SizedBox(height: 12),
                if (userBookings.isEmpty)
                  Text(
                    'មិនទាន់មានប្រវត្តិការកក់ទេ។',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  )
                else
                  for (var i = 0; i < userBookings.take(4).length; i++) ...[
                    if (i > 0)
                      const Divider(height: 20, color: AppColors.outline),
                    Builder(
                      builder: (context) {
                        final b = userBookings[i];
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${b.salonNameKm} · ${b.serviceNameKm}',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${b.appointmentDate.day}/${b.appointmentDate.month}/${b.appointmentDate.year} • ${b.timeSlot}',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _statusLabel(b.status),
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.accentText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: AppPillButton(
              label: user.isActive ? 'ផ្អាកគណនី' : 'បើកគណនីឡើងវិញ',
              expanded: false,
              variant: user.isActive
                  ? AppPillButtonVariant.danger
                  : AppPillButtonVariant.primary,
              onPressed: () {
                ref.read(appDataProvider.notifier).toggleUserActive(user.id);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _UserKpiCard extends StatelessWidget {
  const _UserKpiCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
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
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.displayLarge.copyWith(
              fontSize: 22,
              color: AppColors.accentText,
            ),
          ),
        ],
      ),
    );
  }
}
