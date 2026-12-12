import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/dispute.dart';
import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class AdminPlatformReportsScreen extends ConsumerStatefulWidget {
  const AdminPlatformReportsScreen({super.key});

  @override
  ConsumerState<AdminPlatformReportsScreen> createState() =>
      _AdminPlatformReportsScreenState();
}

class _AdminPlatformReportsScreenState
    extends ConsumerState<AdminPlatformReportsScreen> {
  String _period = 'ខែនេះ';

  void _openToolsMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppColors.radiusXl),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ឧបករណ៍គ្រប់គ្រងប្រព័ន្ធ', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.category_outlined,
                    color: AppColors.accentText),
                title: const Text('ប្រភេទសេវាកម្ម'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/admin/categories');
                },
              ),
              ListTile(
                leading: const Icon(Icons.campaign_outlined,
                    color: AppColors.accentText),
                title: const Text('ផ្ទាំងផ្សាយ និងប្រូម៉ូសិន'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/admin/banners');
                },
              ),
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined,
                    color: AppColors.accentText),
                title: const Text('ផ្ញើសេចក្តីជូនដំណឹង'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/admin/announcements');
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined,
                    color: AppColors.accentText),
                title: const Text('ការកំណត់ប្រព័ន្ធ'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/admin/settings');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final totalGmv = data.bookings.fold<double>(0, (s, b) => s + b.totalUsd);
    final activeSalons = data.salons
        .where((s) => s.status == SalonApprovalStatus.approved)
        .length;
    final openDisputes = data.disputes
        .where((d) => d.status != DisputeStatus.resolved)
        .length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(appDataProvider.notifier).refreshFromFirestore(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('របាយការណ៍', style: AppTypography.headlineLarge),
                ),
                PopupMenuButton<String>(
                  initialValue: _period,
                  onSelected: (v) => setState(() => _period = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'សប្តាហ៍នេះ', child: Text('សប្តាហ៍នេះ')),
                    PopupMenuItem(value: 'ខែនេះ', child: Text('ខែនេះ')),
                    PopupMenuItem(value: 'ឆ្នាំនេះ', child: Text('ឆ្នាំនេះ')),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppColors.radiusPill),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_period, style: AppTypography.labelSmall),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: _openToolsMenu,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        'ឧបករណ៍',
                        style: AppTypography.labelSmall.copyWith(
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
            Row(
              children: [
                Expanded(
                  child: _ReportKpiCard(
                    label: 'ការកក់សរុប',
                    value: '${data.bookings.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ReportKpiCard(
                    label: 'ទំហំប្រតិបត្តិការសរុប',
                    value: '\$${(totalGmv + 1240).toStringAsFixed(0)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ReportKpiCard(
                    label: 'ហាងកំពុងដំណើរការ',
                    value: '$activeSalons',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ReportKpiCard(
                    label: 'វិវាទកំពុងបើក',
                    value: '$openDisputes',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('វិវាទថ្មីៗ', style: AppTypography.titleLarge),
            const SizedBox(height: 12),
            if (data.disputes.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Text(
                  'មិនទាន់មានវិវាទនៅឡើយទេ។',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            ...data.disputes.map((d) {
              final isResolved = d.status == DisputeStatus.resolved;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                            'ការកក់ ${d.bookingCode}',
                            style: AppTypography.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isResolved
                                ? AppColors.successSoft
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(
                              AppColors.radiusPill,
                            ),
                          ),
                          child: Text(
                            isResolved ? 'បានដោះស្រាយ' : 'កំពុងបើក',
                            style: AppTypography.labelSmall.copyWith(
                              color: isResolved
                                  ? AppColors.success
                                  : AppColors.onPrimarySoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'អតិថិជន៖ ${d.customerName} · ហាង៖ ${d.salonNameKm}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'បញ្ហា៖ ${d.reasonKm}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppColors.radiusPill),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        onTap: () => context.push('/admin/disputes/${d.id}'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 9,
                          ),
                          child: Text(
                            'ពិនិត្យករណី',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        ),
      ),
    );
  }
}

class _ReportKpiCard extends StatelessWidget {
  const _ReportKpiCard({required this.label, required this.value});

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
          const SizedBox(height: 10),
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
