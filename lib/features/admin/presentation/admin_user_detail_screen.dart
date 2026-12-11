import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminUserDetailScreen extends ConsumerWidget {
  const AdminUserDetailScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(appDataProvider).users;
    final user = users.firstWhere(
      (u) => u.id == userId,
      orElse: () => users.first,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ព័ត៌មានអ្នកប្រើប្រាស់'),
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
                Text(user.name, style: AppTypography.headlineMedium),
                const SizedBox(height: 6),
                Text('តួនាទី: ${user.role.name}', style: AppTypography.bodyMedium),
                Text('ទូរស័ព្ទ: ${user.phone}', style: AppTypography.bodyMedium),
                Text('អ៊ីមែល: ${user.email}', style: AppTypography.bodySmall),
                Text(
                  'ស្ថានភាព: ${user.isActive ? 'សកម្ម' : 'ត្រូវបានផ្អាក'}',
                  style: AppTypography.labelMedium.copyWith(
                    color: user.isActive ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppPillButton(
            label: user.isActive ? 'បិទគណនីបណ្តោះអាសន្ន' : 'បើកគណនីឡើងវិញ',
            variant: user.isActive
                ? AppPillButtonVariant.danger
                : AppPillButtonVariant.primary,
            onPressed: () {
              ref.read(appDataProvider.notifier).toggleUserActive(user.id);
            },
          ),
        ],
      ),
    );
  }
}
