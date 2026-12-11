import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class AdminSalonApprovalScreen extends ConsumerWidget {
  const AdminSalonApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salons = ref.watch(appDataProvider).salons;
    final pending = salons
        .where((s) => s.status == SalonApprovalStatus.pending)
        .toList();
    final reviewed = salons
        .where((s) => s.status != SalonApprovalStatus.pending)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('អនុម័តហាងថ្មី', style: AppTypography.headlineLarge),
                IconButton(
                  onPressed: () => context.push('/admin/settings'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainer,
                    side: const BorderSide(color: AppColors.outline),
                  ),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'កំពុងរង់ចាំការពិនិត្យ (${pending.length})',
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: 10),
            if (pending.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Text(
                  'មិនមានសំណើចុះឈ្មោះហាងថ្មីដែលកំពុងរង់ចាំទេ។',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              )
            else
              ...pending.map(
                (s) => _ApprovalCard(
                  salon: s,
                  badgeLabel: 'រង់ចាំអនុម័ត',
                  badgeBg: AppColors.warningSoft,
                  badgeFg: AppColors.warning,
                  onTap: () => context.push('/admin/approvals/${s.id}'),
                ),
              ),
            const SizedBox(height: 20),
            Text('បានពិនិត្យរួច (${reviewed.length})',
                style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            ...reviewed.map((s) {
              final (label, bg, fg) = switch (s.status) {
                SalonApprovalStatus.approved => (
                    'បានអនុម័ត',
                    AppColors.successSoft,
                    AppColors.success,
                  ),
                SalonApprovalStatus.rejected => (
                    'បានបដិសេធ',
                    AppColors.errorSoft,
                    AppColors.error,
                  ),
                SalonApprovalStatus.suspended => (
                    'បានផ្អាក',
                    AppColors.errorSoft,
                    AppColors.error,
                  ),
                SalonApprovalStatus.pending => (
                    'រង់ចាំ',
                    AppColors.warningSoft,
                    AppColors.warning,
                  ),
              };
              return _ApprovalCard(
                salon: s,
                badgeLabel: label,
                badgeBg: bg,
                badgeFg: fg,
                onTap: () => context.push('/admin/approvals/${s.id}'),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.salon,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeFg,
    required this.onTap,
  });

  final Salon salon;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
        border: Border.all(color: AppColors.outline),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(salon.nameKm, style: AppTypography.titleMedium),
        subtitle: Text('${salon.district} • ${salon.phone}',
            style: AppTypography.bodySmall),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(AppColors.radiusPill),
          ),
          child: Text(
            badgeLabel,
            style: AppTypography.labelSmall.copyWith(
              color: badgeFg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
