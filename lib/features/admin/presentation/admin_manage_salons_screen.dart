import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';

class AdminManageSalonsScreen extends ConsumerStatefulWidget {
  const AdminManageSalonsScreen({super.key});

  @override
  ConsumerState<AdminManageSalonsScreen> createState() =>
      _AdminManageSalonsScreenState();
}

class _AdminManageSalonsScreenState
    extends ConsumerState<AdminManageSalonsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final salons = ref.watch(appDataProvider).salons.where((s) {
      if (_query.isEmpty) return true;
      return s.nameKm.toLowerCase().contains(_query.toLowerCase()) ||
          s.district.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('គ្រប់គ្រងហាងទាំងអស់',
                      style: AppTypography.headlineLarge),
                  const SizedBox(height: 12),
                  AppTextField(
                    hintText: 'ស្វែងរកឈ្មោះហាង ឬខណ្ឌ...',
                    prefixIcon: Icons.search_rounded,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: salons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final s = salons[i];
                  final isSuspended =
                      s.status == SalonApprovalStatus.suspended;
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius:
                          BorderRadius.circular(AppColors.radiusCard),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: ListTile(
                      onTap: () => context.push('/admin/salons/${s.id}'),
                      title: Text(s.nameKm, style: AppTypography.titleMedium),
                      subtitle: Text('${s.district} • ★ ${s.rating}',
                          style: AppTypography.bodySmall),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSuspended
                              ? AppColors.errorSoft
                              : AppColors.successSoft,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusPill),
                        ),
                        child: Text(
                          isSuspended ? 'បានផ្អាក' : 'សកម្ម',
                          style: AppTypography.labelSmall.copyWith(
                            color: isSuspended
                                ? AppColors.error
                                : AppColors.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
