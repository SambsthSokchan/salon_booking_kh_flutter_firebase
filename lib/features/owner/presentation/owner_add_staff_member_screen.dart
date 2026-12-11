import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/staff_member.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerAddStaffMemberScreen extends ConsumerStatefulWidget {
  const OwnerAddStaffMemberScreen({super.key});

  @override
  ConsumerState<OwnerAddStaffMemberScreen> createState() =>
      _OwnerAddStaffMemberScreenState();
}

class _OwnerAddStaffMemberScreenState
    extends ConsumerState<OwnerAddStaffMemberScreen> {
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final staffList =
        ref.watch(appDataProvider).staff.where((s) => s.salonId == salon.id).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បុគ្គលិក និងជាងជំនាញ'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('បន្ថែមជាងថ្មី', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះបុគ្គលិក',
            hintText: 'ឧ. កញ្ញា ចន្ទ្រា',
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _roleCtrl,
            label: 'តួនាទី / ជំនាញ',
            hintText: 'ឧ. ជាងកាត់សក់ជំនាញ',
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទ',
            keyboardType: TextInputType.phone,
            hintText: '012 445 667',
          ),
          const SizedBox(height: 16),
          AppPillButton(
            label: 'បន្ថែមបុគ្គលិក',
            onPressed: () {
              if (_nameCtrl.text.trim().isEmpty) return;
              ref.read(appDataProvider.notifier).addStaffMember(
                    StaffMember(
                      id: 'stf_${DateTime.now().millisecondsSinceEpoch}',
                      salonId: salon.id,
                      name: _nameCtrl.text.trim(),
                      roleKm: _roleCtrl.text.trim().isEmpty
                          ? 'ជាងជំនាញ'
                          : _roleCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                    ),
                  );
              _nameCtrl.clear();
              _roleCtrl.clear();
              _phoneCtrl.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានបន្ថែមបុគ្គលិកថ្មី!')),
              );
            },
          ),
          const SizedBox(height: 24),
          Text('បុគ្គលិកបច្ចុប្បន្ន (${staffList.length})',
              style: AppTypography.titleLarge),
          const SizedBox(height: 10),
          ...staffList.map(
            (st) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(Icons.person_rounded,
                        color: AppColors.onPrimarySoft),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(st.name, style: AppTypography.titleMedium),
                        Text('${st.roleKm} • ${st.phone}',
                            style: AppTypography.bodySmall),
                      ],
                    ),
                  ),
                  Text('★ ${st.rating}', style: AppTypography.labelMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppPillButton(
            label: 'រួចរាល់',
            variant: AppPillButtonVariant.outlined,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
