import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/dispute.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminDisputeCaseReviewScreen extends ConsumerStatefulWidget {
  const AdminDisputeCaseReviewScreen({super.key, required this.disputeId});

  final String disputeId;

  @override
  ConsumerState<AdminDisputeCaseReviewScreen> createState() =>
      _AdminDisputeCaseReviewScreenState();
}

class _AdminDisputeCaseReviewScreenState
    extends ConsumerState<AdminDisputeCaseReviewScreen> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disputes = ref.watch(appDataProvider).disputes;
    final dispute = disputes.firstWhere(
      (d) => d.id == widget.disputeId,
      orElse: () => disputes.first,
    );

    final (statusLabel, badgeBg, badgeFg) = switch (dispute.status) {
      DisputeStatus.open => (
          'កំពុងបើក',
          AppColors.primarySoft,
          AppColors.onPrimarySoft,
        ),
      DisputeStatus.underReview => (
          'កំពុងពិនិត្យ',
          AppColors.warningSoft,
          AppColors.warning,
        ),
      DisputeStatus.resolved => (
          'បានដោះស្រាយ',
          AppColors.successSoft,
          AppColors.success,
        ),
    };

    final isResolved = dispute.status == DisputeStatus.resolved;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'វិវាទ ${dispute.bookingCode}',
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
            ),
            child: Text(
              statusLabel,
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
              children: [
                _DisputeRow('អតិថិជន', dispute.customerName),
                const SizedBox(height: 10),
                _DisputeRow('ហាង', dispute.salonNameKm),
                const SizedBox(height: 10),
                _DisputeRow(
                  'ទឹកប្រាក់',
                  CurrencyFormatter.formatDual(dispute.amountUsd),
                  highlight: true,
                ),
                const SizedBox(height: 10),
                _DisputeRow('បញ្ហា', dispute.reasonKm),
              ],
            ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'សេចក្តីថ្លែងការណ៍របស់អតិថិជន',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '«${dispute.reasonKm}»',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _noteCtrl,
            label: 'កំណត់ត្រាដំណោះស្រាយ',
            hintText: 'បន្ថែមកំណត់ត្រាផ្ទៃក្នុង ឬមូលហេតុនៃការសម្រេចចិត្ត...',
            maxLines: 3,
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
                  label: 'ដោះស្រាយ',
                  variant: AppPillButtonVariant.outlined,
                  onPressed: isResolved
                      ? null
                      : () {
                          ref.read(appDataProvider.notifier).resolveDispute(
                                dispute.id,
                                DisputeStatus.resolved,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('បានដោះស្រាយករណីវិវាទ!'),
                            ),
                          );
                          context.pop();
                        },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppPillButton(
                  label: 'អនុម័តសងប្រាក់',
                  onPressed: isResolved
                      ? null
                      : () {
                          ref.read(appDataProvider.notifier).resolveDispute(
                                dispute.id,
                                DisputeStatus.resolved,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('បានអនុម័តសងប្រាក់វិញដោយជោគជ័យ!'),
                            ),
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

class _DisputeRow extends StatelessWidget {
  const _DisputeRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
              color: highlight ? AppColors.accentText : AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
