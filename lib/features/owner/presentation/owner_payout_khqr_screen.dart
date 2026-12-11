import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerPayoutKhqrScreen extends ConsumerStatefulWidget {
  const OwnerPayoutKhqrScreen({super.key});

  @override
  ConsumerState<OwnerPayoutKhqrScreen> createState() =>
      _OwnerPayoutKhqrScreenState();
}

class _OwnerPayoutKhqrScreenState extends ConsumerState<OwnerPayoutKhqrScreen> {
  final _amountCtrl = TextEditingController(text: '150');

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ដកប្រាក់តាម KHQR',
        actions: [
          TextButton(
            onPressed: () => context.push('/owner/payout-history'),
            child: Text(
              'ប្រវត្តិ',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primarySoft.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('សមតុល្យអាចដកបាន', style: AppTypography.bodySmall),
                Text(
                  CurrencyFormatter.formatDual(485),
                  style: AppTypography.mono(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentText,
                  ),
                ),
                const SizedBox(height: 6),
                Text('គណនីទទួល: ${salon.khqrAccountId}',
                    style: AppTypography.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _amountCtrl,
            label: 'ចំនួនទឹកប្រាក់ដក (USD)',
            keyboardType: TextInputType.number,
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
          child: AppPillButton(
            label: 'ស្នើសុំដកប្រាក់',
            onPressed: () {
              final amt = double.tryParse(_amountCtrl.text.trim()) ?? 150;
              ref.read(appDataProvider.notifier).requestPayout(
                    salonId: salon.id,
                    amountUsd: amt,
                    account: salon.khqrAccountId,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានផ្ញើសំណើដកប្រាក់តាម KHQR!')),
              );
              context.push('/owner/payout-history');
            },
          ),
        ),
      ),
    );
  }
}
