import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class RequestSalonScreen extends ConsumerStatefulWidget {
  const RequestSalonScreen({super.key});

  @override
  ConsumerState<RequestSalonScreen> createState() => _RequestSalonScreenState();
}

class _RequestSalonScreenState extends ConsumerState<RequestSalonScreen> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String _selectedDistrict = 'បឹងកេងកង ១, ភ្នំពេញ';

  static const _districtOptions = [
    'បឹងកេងកង ១, ភ្នំពេញ',
    'ដូនពេញ, ភ្នំពេញ',
    'ចំការមន, ភ្នំពេញ',
    'ទួលគោក, ភ្នំពេញ',
    'សែនសុខ, ភ្នំពេញ',
    'ជ្រោយចង្វារ, ភ្នំពេញ',
    'ផ្សេងៗ',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ស្នើសុំបន្ថែមហាង'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.storefront_outlined,
                color: AppColors.onPrimarySoft,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'មិនឃើញហាងដែលអ្នកចូលចិត្តមែនទេ?',
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'ប្រាប់ព័ត៌មានលម្អិតមកយើង ហើយយើងនឹង\nអញ្ជើញពួកគេឱ្យចូលរួមជាមួយ SalonBooking។',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 22),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះហាង',
            hintText: 'ឧ. ហាងកែសម្ផស្ស លីលី',
          ),
          const SizedBox(height: 16),
          Text('ខណ្ឌ / សង្កាត់', style: AppTypography.labelMedium),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _selectedDistrict,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.onSurfaceMuted,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceContainer,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusInput),
                borderSide: const BorderSide(color: AppColors.inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusInput),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            items: _districtOptions
                .map(
                  (d) => DropdownMenuItem<String>(
                    value: d,
                    child: Text(d, style: AppTypography.bodyMedium),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedDistrict = v);
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _contactCtrl,
            label: 'លេខទូរស័ព្ទ ឬទំព័រ Facebook ហាង (ស្រេចចិត្ត)',
            hintText: 'ឧ. 012 345 678 ឬ fb.com/lilysalon',
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _reasonCtrl,
            label: 'ហេតុអ្វីបានជាអ្នកណែនាំហាងនេះ? (ស្រេចចិត្ត)',
            hintText: 'ឧ. ធ្វើក្រចកស្អាត និងបុគ្គលិករួសរាយ',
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
          child: AppPillButton(
            label: 'ផ្ញើសំណើ',
            onPressed: () {
              final name = _nameCtrl.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('សូមបញ្ចូលឈ្មោះហាង')),
                );
                return;
              }
              ref.read(appDataProvider.notifier).submitSalonRequest(
                    '$name - $_selectedDistrict',
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('សូមអរគុណ! យើងបានទទួលសំណើរបស់អ្នក។'),
                ),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
