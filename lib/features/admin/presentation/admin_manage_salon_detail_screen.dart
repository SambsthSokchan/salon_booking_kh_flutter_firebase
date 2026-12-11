import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminManageSalonDetailScreen extends ConsumerWidget {
  const AdminManageSalonDetailScreen({super.key, required this.salonId});

  final String salonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salons = ref.watch(appDataProvider).salons;
    final salon = salons.firstWhere(
      (s) => s.id == salonId,
      orElse: () => salons.first,
    );
    final isSuspended = salon.status == SalonApprovalStatus.suspended;

    void suspendWithReason() {
      final ctrl = TextEditingController();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('ផ្អាកដំណើរការហាង'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'មូលហេតុនៃការផ្អាក *',
              hintText: 'ឧ. ល្មើសគោលការណ៍សេវាកម្ម...',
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
                if (ctrl.text.trim().isEmpty) return;
                ref.read(appDataProvider.notifier).updateSalonStatus(
                      salon.id,
                      SalonApprovalStatus.suspended,
                      reason: ctrl.text.trim(),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('បញ្ជាក់ការផ្អាក'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'គ្រប់គ្រងព័ត៌មានហាង'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(salon.nameKm, style: AppTypography.headlineMedium),
                const SizedBox(height: 4),
                Text('${salon.addressKm} • ${salon.district}',
                    style: AppTypography.bodySmall),
                const SizedBox(height: 8),
                Text('ទូរស័ព្ទ: ${salon.phone}', style: AppTypography.bodyMedium),
                Text('ពិន្ទុ: ★ ${salon.rating} (${salon.reviewCount} មតិ)',
                    style: AppTypography.bodyMedium),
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
                      'មូលហេតុផ្អាក: ${salon.statusReason}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isSuspended)
            AppPillButton(
              label: 'ដាក់ឱ្យដំណើរការឡើងវិញ (Reactivate)',
              onPressed: () {
                ref.read(appDataProvider.notifier).updateSalonStatus(
                      salon.id,
                      SalonApprovalStatus.approved,
                    );
                context.pop();
              },
            )
          else
            AppPillButton(
              label: 'ផ្អាកដំណើរការហាង (Suspend)',
              variant: AppPillButtonVariant.danger,
              onPressed: suspendWithReason,
            ),
        ],
      ),
    );
  }
}
