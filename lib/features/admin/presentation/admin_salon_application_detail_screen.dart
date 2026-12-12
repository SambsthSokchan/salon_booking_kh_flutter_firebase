import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminSalonApplicationDetailScreen extends ConsumerWidget {
  const AdminSalonApplicationDetailScreen({super.key, required this.salonId});

  final String salonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salons = data.salons;
    final salon = salons.firstWhere(
      (s) => s.id == salonId,
      orElse: () => salons.first,
    );
    final owner = data.users.where((u) => u.id == salon.ownerId).firstOrNull;
    final (badgeLabel, badgeBg, badgeFg) = switch (salon.status) {
      SalonApprovalStatus.pending => (
          'កំពុងរង់ចាំ',
          AppColors.primarySoft,
          AppColors.onPrimarySoft,
        ),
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
          AppColors.surfaceContainerLow,
          AppColors.onSurfaceMuted,
        ),
    };

    void rejectWithReason() {
      final reasonCtrl = TextEditingController();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('បដិសេធសំណើចុះឈ្មោះ'),
          content: TextField(
            controller: reasonCtrl,
            decoration: const InputDecoration(
              labelText: 'មូលហេតុនៃការបដិសេធ *',
              hintText: 'ឧ. ឯកសារអាជីវកម្មមិនច្បាស់...',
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
                final reason = reasonCtrl.text.trim();
                if (reason.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('សូមបញ្ចូលមូលហេតុនៃការបដិសេធ!'),
                    ),
                  );
                  return;
                }
                ref.read(appDataProvider.notifier).updateSalonStatus(
                      salon.id,
                      SalonApprovalStatus.rejected,
                      reason: reason,
                    );
                Navigator.pop(ctx);
                context.pop();
              },
              child: const Text('បញ្ជាក់ការបដិសេធ'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ព័ត៌មានលម្អិតពាក្យស្នើសុំ',
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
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
        ],
      ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(salon.nameKm, style: AppTypography.titleLarge),
                const SizedBox(height: 6),
                Text(
                  '${salon.district}, ${salon.addressKm}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                if (salon.statusReason != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorSoft,
                      borderRadius:
                          BorderRadius.circular(AppColors.radiusDefault),
                    ),
                    child: Text(
                      'មូលហេតុ: ${salon.statusReason}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                _RowItem('ឈ្មោះម្ចាស់ហាង', owner?.name ?? 'ម្ចាស់ហាង'),
                const SizedBox(height: 10),
                _RowItem('លេខទូរស័ព្ទ', salon.phone),
                const SizedBox(height: 10),
                const _RowItem('ម៉ោងធ្វើការ', '09:00 - 20:00 (រាល់ថ្ងៃ)'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('រូបភាពដែលបានដាក់ស្នើ', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _SubmittedDocTile(
                  icon: Icons.storefront_outlined,
                  label: 'មុខហាង',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SubmittedDocTile(
                  icon: Icons.chair_outlined,
                  label: 'ខាងក្នុងហាង',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _SubmittedDocTile(
                  icon: Icons.badge_outlined,
                  label: 'អាជ្ញាប័ណ្ណ\nអាជីវកម្ម',
                ),
              ),
            ],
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
          child: Row(
            children: [
              Expanded(
                child: AppPillButton(
                  label: 'បដិសេធ',
                  variant: AppPillButtonVariant.outlined,
                  onPressed: rejectWithReason,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppPillButton(
                  label: 'អនុម័តហាង',
                  onPressed: () {
                    ref.read(appDataProvider.notifier).updateSalonStatus(
                          salon.id,
                          SalonApprovalStatus.approved,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('បានអនុម័តហាង ${salon.nameKm}!')),
                    );
                    context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmittedDocTile extends StatelessWidget {
  const _SubmittedDocTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.onPrimarySoft, size: 26),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.onPrimarySoft,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall),
        Flexible(
          child: Text(
            value,
            style: AppTypography.labelLarge,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
