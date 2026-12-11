import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/promotion.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerCreatePromotionScreen extends ConsumerStatefulWidget {
  const OwnerCreatePromotionScreen({super.key});

  @override
  ConsumerState<OwnerCreatePromotionScreen> createState() =>
      _OwnerCreatePromotionScreenState();
}

class _OwnerCreatePromotionScreenState
    extends ConsumerState<OwnerCreatePromotionScreen> {
  final _titleCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _percentCtrl = TextEditingController(text: '15');
  final _maxDiscountCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    _titleCtrl.dispose();
    _codeCtrl.dispose();
    _percentCtrl.dispose();
    _maxDiscountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បង្កើតប្រូម៉ូសិនថ្មី'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _titleCtrl,
            label: 'ចំណងជើងប្រូម៉ូសិន',
            hintText: 'ឧ. បញ្ចុះតម្លៃពិសេស 15% ចុងសប្តាហ៍',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _codeCtrl,
            label: 'កូដប្រូម៉ូសិន',
            hintText: 'ឧ. ROSE15',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _percentCtrl,
            label: 'ភាគរយបញ្ចុះ (%)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _maxDiscountCtrl,
            label: 'បញ្ចុះអតិបរមា (USD)',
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
            label: 'បង្ហោះប្រូម៉ូសិន',
            onPressed: () {
              ref.read(appDataProvider.notifier).addPromotion(
                    Promotion(
                      id: 'promo_${DateTime.now().millisecondsSinceEpoch}',
                      salonId: salon.id,
                      titleKm: _titleCtrl.text.trim().isEmpty
                          ? 'ប្រូម៉ូសិនពិសេស'
                          : _titleCtrl.text.trim(),
                      code: _codeCtrl.text.trim().isEmpty
                          ? 'SALON15'
                          : _codeCtrl.text.trim().toUpperCase(),
                      discountPercent:
                          int.tryParse(_percentCtrl.text.trim()) ?? 15,
                      maxDiscountUsd:
                          double.tryParse(_maxDiscountCtrl.text.trim()) ?? 10,
                      validUntilLabel: '៣១ មករា ២០២៧',
                    ),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានបង្កើតប្រូម៉ូសិនដោយជោគជ័យ!')),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
