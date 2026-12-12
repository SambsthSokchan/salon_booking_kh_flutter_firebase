import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class AdminManageSalonsScreen extends ConsumerStatefulWidget {
  const AdminManageSalonsScreen({super.key});

  @override
  ConsumerState<AdminManageSalonsScreen> createState() =>
      _AdminManageSalonsScreenState();
}

class _AdminManageSalonsScreenState
    extends ConsumerState<AdminManageSalonsScreen> {
  String _query = '';
  int _filterIndex = 0; // 0: all, 1: active, 2: suspended

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final activeCount = data.salons
        .where((s) => s.status == SalonApprovalStatus.approved)
        .length;

    final salons = data.salons.where((s) {
      if (s.status != SalonApprovalStatus.approved &&
          s.status != SalonApprovalStatus.suspended) {
        return false;
      }
      final matchesFilter = switch (_filterIndex) {
        1 => s.status == SalonApprovalStatus.approved,
        2 => s.status == SalonApprovalStatus.suspended,
        _ => true,
      };
      if (!matchesFilter) return false;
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
                  Text('ហាងទាំងអស់', style: AppTypography.headlineLarge),
                  const SizedBox(height: 2),
                  Text(
                    'ហាងកំពុងដំណើរការ $activeCount នៅភ្នំពេញ',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'ស្វែងរកហាង ឬខណ្ឌ...',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.onSurfaceMuted,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceContainer,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        borderSide:
                            const BorderSide(color: AppColors.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        borderSide:
                            const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _SalonFilterChip(
                        label: 'ទាំងអស់',
                        selected: _filterIndex == 0,
                        onTap: () => setState(() => _filterIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      _SalonFilterChip(
                        label: 'សកម្ម',
                        selected: _filterIndex == 1,
                        onTap: () => setState(() => _filterIndex = 1),
                      ),
                      const SizedBox(width: 8),
                      _SalonFilterChip(
                        label: 'ត្រូវបានផ្អាក',
                        selected: _filterIndex == 2,
                        onTap: () => setState(() => _filterIndex = 2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: salons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final s = salons[i];
                  final isSuspended =
                      s.status == SalonApprovalStatus.suspended;
                  final owner =
                      data.users.where((u) => u.id == s.ownerId).firstOrNull;
                  return Material(
                    color: AppColors.surfaceContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppColors.radiusCard),
                      side: const BorderSide(color: AppColors.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/admin/salons/${s.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.nameKm,
                                    style: AppTypography.titleLarge,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSuspended
                                        ? AppColors.surfaceContainerLow
                                        : AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(
                                      AppColors.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    isSuspended ? 'ត្រូវបានផ្អាក' : 'សកម្ម',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: isSuspended
                                          ? AppColors.onSurfaceMuted
                                          : AppColors.onPrimarySoft,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  '${s.district} • ',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Color(0xFFE5A00D),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  s.rating.toStringAsFixed(1),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'ម្ចាស់ហាង៖ ${owner?.name ?? 'ម្ចាស់ហាង'}',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    if (isSuspended) {
                                      ref
                                          .read(appDataProvider.notifier)
                                          .updateSalonStatus(
                                            s.id,
                                            SalonApprovalStatus.approved,
                                          );
                                    } else {
                                      context.push('/admin/salons/${s.id}');
                                    }
                                  },
                                  child: Text(
                                    isSuspended
                                        ? 'ដំណើរការឡើងវិញ'
                                        : 'គ្រប់គ្រង',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: AppColors.accentText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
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

class _SalonFilterChip extends StatelessWidget {
  const _SalonFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primarySoft : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.onPrimarySoft : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
