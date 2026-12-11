import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class RegisterSalonScreen extends ConsumerStatefulWidget {
  const RegisterSalonScreen({super.key});

  @override
  ConsumerState<RegisterSalonScreen> createState() =>
      _RegisterSalonScreenState();
}

class _RegisterSalonScreenState extends ConsumerState<RegisterSalonScreen> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _khqrCtrl = TextEditingController();
  String _district = 'បឹងកេងកង ១';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _khqrCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ចុះឈ្មោះហាងថ្មី'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('ព័ត៌មានមូលដ្ឋានរបស់ហាង', style: AppTypography.titleLarge),
          const SizedBox(height: 14),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះហាង (ភាសាខ្មែរ)',
            hintText: 'ឧ. អប្សរា រ៉ូស សាឡន',
          ),
          const SizedBox(height: 14),
          Text('ខណ្ឌនៅភ្នំពេញ', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kPhnomPenhDistricts.where((d) => d != 'ទាំងអស់').map((d) {
              return ChoiceChip(
                label: Text(d),
                selected: _district == d,
                onSelected: (_) => setState(() => _district = d),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _addressCtrl,
            label: 'អាសយដ្ឋានលម្អិត',
            hintText: 'ផ្ទះលេខ ផ្លូវ សង្កាត់...',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទទំនាក់ទំនង',
            keyboardType: TextInputType.phone,
            hintText: '016 772 310',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _khqrCtrl,
            label: 'គណនី KHQR (Bakong / ABA)',
            hintText: 'apsara_rose@aba',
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
            label: 'ដាក់ស្នើចុះឈ្មោះហាង',
            onPressed: () {
              final salon = ref.read(ownerSalonProvider);
              ref.read(appDataProvider.notifier).updateSalonProfile(
                    salon.copyWith(
                      nameKm: _nameCtrl.text.trim().isEmpty
                          ? salon.nameKm
                          : _nameCtrl.text.trim(),
                      district: _district,
                      addressKm: _addressCtrl.text.trim().isEmpty
                          ? salon.addressKm
                          : _addressCtrl.text.trim(),
                      status: SalonApprovalStatus.approved,
                    ),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានដាក់ស្នើព័ត៌មានហាងដោយជោគជ័យ!')),
              );
              context.go('/owner/dashboard');
            },
          ),
        ),
      ),
    );
  }
}
