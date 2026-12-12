import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminManageSalonDetailScreen extends ConsumerStatefulWidget {
  const AdminManageSalonDetailScreen({super.key, required this.salonId});

  final String salonId;

  @override
  ConsumerState<AdminManageSalonDetailScreen> createState() =>
      _AdminManageSalonDetailScreenState();
}

class _AdminManageSalonDetailScreenState
    extends ConsumerState<AdminManageSalonDetailScreen> {
  bool _featuredOnHome = true;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = data.salons.firstWhere(
      (s) => s.id == widget.salonId,
      orElse: () => data.salons.first,
    );
    final owner = data.users.where((u) => u.id == salon.ownerId).firstOrNull;
    final salonBookings =
        data.bookings.where((b) => b.salonId == salon.id).toList();
    final totalRevenue = salonBookings
        .where((b) => b.status == BookingStatus.completed)
        .fold<double>(0, (sum, b) => sum + b.totalUsd);
    final isSuspended = salon.status == SalonApprovalStatus.suspended;

    void suspendWithReason() {
      final ctrl = TextEditingController();
      showDialog<void>(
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
      appBar: AppTopBar(
        title: salon.nameKm,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isSuspended
                  ? AppColors.surfaceContainerLow
                  : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: _SalonKpiCard(
                  label: 'ការកក់',
                  value: '${salonBookings.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SalonKpiCard(
                  label: 'ពិន្ទុ',
                  value: '${salon.rating.toStringAsFixed(1)} ★',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SalonKpiCard(
                  label: 'ចំណូល',
                  value: '\$${totalRevenue.toStringAsFixed(0)}',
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
              children: [
                _DetailRow('ម្ចាស់ហាង', owner?.name ?? 'ម្ចាស់ហាង'),
                const SizedBox(height: 10),
                _DetailRow('ទីតាំង', '${salon.addressKm}, ${salon.district}'),
                const SizedBox(height: 10),
                _DetailRow('លេខទូរស័ព្ទ', salon.phone),
                const SizedBox(height: 10),
                const _DetailRow('ថ្ងៃចូលរួម', '១៥ សីហា ២០២៦'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'បង្ហាញពិសេសលើទំព័រដើម',
                        style: AppTypography.bodyMedium,
                      ),
                      Switch(
                        value: _featuredOnHome,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => setState(() => _featuredOnHome = v),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.outline),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ទទួលការកក់', style: AppTypography.bodyMedium),
                      Switch(
                        value: salon.isOpenNow,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) {
                          ref
                              .read(appDataProvider.notifier)
                              .updateSalonProfile(salon.copyWith(isOpenNow: v));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (salon.statusReason != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorSoft,
                borderRadius: BorderRadius.circular(AppColors.radiusDefault),
              ),
              child: Text(
                'មូលហេតុផ្អាក: ${salon.statusReason}',
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          ],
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
            child: isSuspended
                ? AppPillButton(
                    label: 'ដំណើរការហាងឡើងវិញ',
                    expanded: false,
                    onPressed: () {
                      ref.read(appDataProvider.notifier).updateSalonStatus(
                            salon.id,
                            SalonApprovalStatus.approved,
                          );
                      context.pop();
                    },
                  )
                : AppPillButton(
                    label: 'ផ្អាកដំណើរការហាង',
                    expanded: false,
                    variant: AppPillButtonVariant.danger,
                    onPressed: suspendWithReason,
                  ),
          ),
        ),
      ),
    );
  }
}

class _SalonKpiCard extends StatelessWidget {
  const _SalonKpiCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.accentText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.onSurfaceMuted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
