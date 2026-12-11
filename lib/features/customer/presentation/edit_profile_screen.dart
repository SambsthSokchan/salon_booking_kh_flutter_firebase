import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _districtCtrl;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider);
    _nameCtrl = TextEditingController(text: user?.name ?? 'សុខ ចន្ទ្រា');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '012 889 456');
    _districtCtrl =
        TextEditingController(text: user?.district ?? 'បឹងកេងកង ១');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _districtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'កែប្រែព័ត៌មានគណនី'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះពេញ',
            prefixIcon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទ',
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_outlined,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _districtCtrl,
            label: 'ខណ្ឌ / ទីតាំង',
            prefixIcon: Icons.location_on_outlined,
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
            label: 'រក្សាទុកការផ្លាស់ប្តូរ',
            onPressed: () {
              ref.read(appDataProvider.notifier).updateProfile(
                    name: _nameCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    district: _districtCtrl.text.trim(),
                  );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
