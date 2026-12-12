import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/promotion.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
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
  final _codeCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();

  bool _isPercent = true;
  String _selectedService = 'ថែរក្សាស្បែកមុខ';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));

  static const _serviceOptions = [
    'សេវាកម្មទាំងអស់',
    'ថែរក្សាស្បែកមុខ',
    'កាត់សក់',
    'ធ្វើក្រចកដៃ',
  ];

  static const _khMonths = [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];

  @override
  void dispose() {
    _codeCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => '${d.day} ${_khMonths[d.month - 1]} ${d.year}';
  String _formatShortDate(DateTime d) => '${d.day} ${_khMonths[d.month - 1]}';

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 7));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final codeText = _codeCtrl.text.trim().isEmpty
        ? 'PROMO'
        : _codeCtrl.text.trim().toUpperCase();
    final valNum = int.tryParse(_valueCtrl.text.trim()) ?? 0;
    final discountLabel = _isPercent ? '$valNum%' : '\$$valNum';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បង្កើតប្រូម៉ូសិន'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'បញ្ចុះតម្លៃ $discountLabel · $codeText',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'មានសុពលភាពសម្រាប់ការកក់$_selectedService · ផុតកំណត់ ${_formatShortDate(_endDate)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('ប្រភេទបញ្ចុះតម្លៃ', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _PromoChip(
                  label: 'ភាគរយ (%)',
                  selected: _isPercent,
                  onTap: () => setState(() => _isPercent = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PromoChip(
                  label: 'ចំនួនទឹកប្រាក់ថេរ (\$)',
                  selected: !_isPercent,
                  onTap: () => setState(() => _isPercent = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _codeCtrl,
                  label: 'លេខកូដប្រូម៉ូសិន',
                  hintText: 'FACIAL20',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  controller: _valueCtrl,
                  label: 'តម្លៃបញ្ចុះ',
                  keyboardType: TextInputType.number,
                  hintText: _isPercent ? '20' : '5',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('អនុវត្តលើសេវាកម្ម', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _serviceOptions.map((srv) {
              return _PromoChip(
                label: srv,
                selected: _selectedService == srv,
                onTap: () => setState(() => _selectedService = srv),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _DateFieldBox(
                  label: 'ថ្ងៃចាប់ផ្តើម',
                  value: _formatDate(_startDate),
                  onTap: () => _pickDate(isStart: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateFieldBox(
                  label: 'ថ្ងៃបញ្ចប់',
                  value: _formatDate(_endDate),
                  onTap: () => _pickDate(isStart: false),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Center(
            heightFactor: 1,
            child: AppPillButton(
              label: 'ផ្សព្វផ្សាយប្រូម៉ូសិន',
              expanded: false,
              onPressed: () {
                ref.read(appDataProvider.notifier).addPromotion(
                      Promotion(
                        id: 'promo_${DateTime.now().millisecondsSinceEpoch}',
                        salonId: salon.id,
                        titleKm:
                            'បញ្ចុះតម្លៃ $discountLabel សម្រាប់$_selectedService',
                        code: codeText,
                        discountPercent: _isPercent ? valNum : 0,
                        maxDiscountUsd:
                            _isPercent ? 10 : valNum.toDouble(),
                        validUntilLabel: _formatDate(_endDate),
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('បានផ្សព្វផ្សាយប្រូម៉ូសិនដោយជោគជ័យ!'),
                  ),
                );
                context.pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoChip extends StatelessWidget {
  const _PromoChip({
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
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelSmall.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget {
  const _DateFieldBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelMedium),
        const SizedBox(height: 6),
        Material(
          color: AppColors.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.radiusInput),
            side: const BorderSide(color: AppColors.inputBorder),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppColors.radiusInput),
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Text(value, style: AppTypography.bodyMedium),
            ),
          ),
        ),
      ],
    );
  }
}
