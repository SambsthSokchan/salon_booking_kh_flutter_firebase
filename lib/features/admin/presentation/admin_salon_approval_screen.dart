import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/models.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class AdminSalonApprovalScreen extends ConsumerStatefulWidget {
  const AdminSalonApprovalScreen({super.key});

  @override
  ConsumerState<AdminSalonApprovalScreen> createState() =>
      _AdminSalonApprovalScreenState();
}

class _AdminSalonApprovalScreenState
    extends ConsumerState<AdminSalonApprovalScreen> {
  int _tabIndex = 0; // 0: pending, 1: approved, 2: rejected

  void _rejectWithReason(Salon salon) {
    final reasonCtrl = TextEditingController();
    showDialog<void>(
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
            },
            child: const Text('បញ្ជាក់ការបដិសេធ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final pending = data.salons
        .where((s) => s.status == SalonApprovalStatus.pending)
        .toList();
    final approved = data.salons
        .where((s) => s.status == SalonApprovalStatus.approved)
        .toList();
    final rejected = data.salons
        .where((s) => s.status == SalonApprovalStatus.rejected)
        .toList();

    final list = switch (_tabIndex) {
      0 => pending,
      1 => approved,
      _ => rejected,
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ការអនុម័តហាង', style: AppTypography.headlineLarge),
                      const SizedBox(height: 2),
                      Text(
                        'ភ្នំពេញ · ផ្នែកគ្រប់គ្រង',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'ផ្ទុកឡើងវិញ',
                  onPressed: () async {
                    final err = await ref
                        .read(appDataProvider.notifier)
                        .refreshFromFirestore();
                    if (!context.mounted) return;
                    if (err != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err)),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.accentText,
                  ),
                ),
                Material(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: () => context.push('/admin/settings'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        'ឧបករណ៍',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.onPrimarySoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _AdminFilterPill(
                    label: 'រង់ចាំ (${pending.length})',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  const SizedBox(width: 8),
                  _AdminFilterPill(
                    label: 'បានអនុម័ត',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  const SizedBox(width: 8),
                  _AdminFilterPill(
                    label: 'បានបដិសេធ',
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                  const SizedBox(width: 8),
                  _AdminFilterPill(
                    label: 'សំណើអតិថិជន (${data.salonRequests.length})',
                    selected: _tabIndex == 3,
                    onTap: () => setState(() => _tabIndex = 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_tabIndex == 3)
              if (data.salonRequests.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Text(
                    'មិនទាន់មានសំណើសុំបន្ថែមហាងពីអតិថិជនទេ។',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                )
              else
                ...data.salonRequests.map(
                  (req) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppColors.radiusCard),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primarySoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_outlined,
                            color: AppColors.onPrimarySoft,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'សំណើសុំបន្ថែមហាងពីអតិថិជន',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(req, style: AppTypography.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
            else if (list.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Text(
                  'មិនមានសំណើហាងនៅក្នុងផ្នែកនេះទេ។',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              )
            else
              ...list.map((s) {
                final owner =
                    data.users.where((u) => u.id == s.ownerId).firstOrNull;
                final (badgeLabel, badgeBg, badgeFg) = switch (s.status) {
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

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    border: Border.all(color: AppColors.outline),
                  ),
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
                              color: badgeBg,
                              borderRadius:
                                  BorderRadius.circular(AppColors.radiusPill),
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
                      const SizedBox(height: 6),
                      Text(
                        '${s.district}, ភ្នំពេញ',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ម្ចាស់ហាង៖ ${owner?.name ?? 'ម្ចាស់ហាង'} · ${s.phone}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => context.push('/admin/approvals/${s.id}'),
                        child: Text(
                          'មើលព័ត៌មានអាជីវកម្ម និងរូបភាព',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.accentText,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      if (s.status == SalonApprovalStatus.pending) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _rejectWithReason(s),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.onSurface,
                                  side:
                                      const BorderSide(color: AppColors.outline),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppColors.radiusPill,
                                    ),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                ),
                                child: const Text('បដិសេធ'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  ref
                                      .read(appDataProvider.notifier)
                                      .updateSalonStatus(
                                        s.id,
                                        SalonApprovalStatus.approved,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('បានអនុម័តហាង ${s.nameKm}!'),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppColors.radiusPill,
                                    ),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                ),
                                child: const Text('អនុម័ត'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _AdminFilterPill extends StatelessWidget {
  const _AdminFilterPill({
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
      color: selected ? AppColors.primary : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
