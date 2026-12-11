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
    final salons = ref.watch(appDataProvider).salons;
    final salon = salons.firstWhere(
      (s) => s.id == salonId,
      orElse: () => salons.first,
    );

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
      appBar: const AppTopBar(title: 'ព័ត៌មានសំណើចុះឈ្មោះហាង'),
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
                Text(salon.name, style: AppTypography.bodySmall),
                const Divider(height: 22),
                _RowItem('ខណ្ឌ', salon.district),
                const SizedBox(height: 8),
                _RowItem('អាសយដ្ឋាន', salon.addressKm),
                const SizedBox(height: 8),
                _RowItem('ទូរស័ព្ទ', salon.phone),
                const SizedBox(height: 8),
                _RowItem('KHQR', salon.khqrAccountId),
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
          const SizedBox(height: 20),
          AppPillButton(
            label: 'អនុម័តហាងនេះ (Approve)',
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
          const SizedBox(height: 10),
          AppPillButton(
            label: 'បដិសេធសំណើ (Reject)',
            variant: AppPillButtonVariant.danger,
            onPressed: rejectWithReason,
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
