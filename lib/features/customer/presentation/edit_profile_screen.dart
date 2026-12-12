import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../auth/data/firebase_auth_repository.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _districtCtrl;
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider);
    _nameCtrl = TextEditingController(text: user?.name ?? 'សុខ ចន្ទ្រា');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '012 889 456');
    _districtCtrl =
        TextEditingController(text: user?.district ?? 'បឹងកេងកង ១');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _districtCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final district = _districtCtrl.text.trim();
    final newPass = _newPassCtrl.text;
    final confirmPass = _confirmPassCtrl.text;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមបញ្ចូលឈ្មោះពេញរបស់អ្នក')),
      );
      return;
    }

    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ')),
      );
      return;
    }

    final wantsPasswordChange =
        newPass.isNotEmpty || confirmPass.isNotEmpty;
    if (wantsPasswordChange) {
      if (newPass.length < 8) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ពាក្យសម្ងាត់ថ្មីត្រូវមានយ៉ាងតិច ៨ តួអក្សរ')),
        );
        return;
      }
      if (newPass != confirmPass) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ពាក្យសម្ងាត់បញ្ជាក់មិនត្រូវគ្នាទេ')),
        );
        return;
      }
    }

    final user = ref.read(authStateProvider);
    if (!AppConfig.useMockData && user != null) {
      setState(() => _isLoading = true);
      final repo = ref.read(firebaseAuthRepositoryProvider);
      final error = await repo.updateUserProfile(
        uid: user.id,
        name: name,
        email: email,
        phone: phone,
        district: district,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
        return;
      }

      if (wantsPasswordChange) {
        final passError = await repo.updatePassword(newPass);
        if (!mounted) return;
        if (passError != null) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(passError)),
          );
          return;
        }
      }
      setState(() => _isLoading = false);
    }

    ref.read(appDataProvider.notifier).updateProfile(
          name: name,
          email: email,
          phone: phone,
          district: district,
        );
    if (wantsPasswordChange && AppConfig.useMockData) {
      ref.read(appDataProvider.notifier).updatePassword(newPass);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('បានរក្សាទុកការផ្លាស់ប្តូរ!')),
    );
    context.pop();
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
            controller: _emailCtrl,
            label: 'អ៊ីមែល',
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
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
          const SizedBox(height: 24),
          Text(
            'ផ្លាស់ប្តូរពាក្យសម្ងាត់ (ស្រេចចិត្ត)',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _newPassCtrl,
            label: 'ពាក្យសម្ងាត់ថ្មី',
            hintText: 'យ៉ាងតិច ៨ តួអក្សរ',
            obscureText: _obscurePass,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
              icon: Icon(
                _obscurePass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _confirmPassCtrl,
            label: 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី',
            hintText: 'បញ្ចូលពាក្យសម្ងាត់ម្តងទៀត',
            obscureText: _obscurePass,
            prefixIcon: Icons.lock_outline_rounded,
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
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _save,
          ),
        ),
      ),
    );
  }
}
