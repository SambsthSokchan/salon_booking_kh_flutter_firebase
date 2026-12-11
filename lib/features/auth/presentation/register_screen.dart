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
import '../data/firebase_auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _identifierCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _agreeTerms = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _identifierCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submitRegister() async {
    final name = _nameCtrl.text.trim();
    final identifier = _identifierCtrl.text.trim();
    final password = _passCtrl.text;

    if (name.isEmpty) {
      _showError('សូមបញ្ចូលឈ្មោះពេញរបស់អ្នក');
      return;
    }

    final isEmail = identifier.contains('@');
    if (isEmail) {
      final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
          .hasMatch(identifier);
      if (!emailValid) {
        _showError('សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ');
        return;
      }
    } else {
      final digitsOnly = identifier.replaceAll(RegExp(r'\D'), '');
      if (digitsOnly.length < 8) {
        _showError('សូមបញ្ចូលអ៊ីមែល ឬលេខទូរស័ព្ទឱ្យបានត្រឹមត្រូវ');
        return;
      }
    }

    if (password.length < 8) {
      _showError('ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៨ តួអក្សរ');
      return;
    }

    if (AppConfig.useMockData) {
      final error = ref.read(appDataProvider.notifier).registerAccount(
            name: name,
            identifier: identifier,
            password: password,
          );
      if (error != null) {
        _showError(error);
        return;
      }
      _showError('បង្កើតគណនីបានជោគជ័យ!');
      context.go('/customer/home');
      return;
    }

    setState(() => _isLoading = true);
    final result =
        await ref.read(firebaseAuthRepositoryProvider).registerAccount(
              name: name,
              identifier: identifier,
              password: password,
            );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.error != null || result.user == null) {
      _showError(result.error ?? 'មិនអាចបង្កើតគណនីបានទេ');
      return;
    }

    ref.read(appDataProvider.notifier).setCurrentUser(result.user!);
    _showError('បង្កើតគណនីបានជោគជ័យ!');
    context.go('/customer/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បង្កើតគណនី'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ចូលរួមជាមួយ SalonBookingKH',
                style: AppTypography.headlineLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'បង្កើតគណនីឥតគិតថ្លៃ ដើម្បីស្វែងរក និងកក់ហាងកាត់សក់ល្អៗនៅភ្នំពេញ។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _nameCtrl,
                label: 'ឈ្មោះពេញ',
                hintText: 'ឧ. សុខ ចន្ទ្រា',
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _identifierCtrl,
                label: 'អ៊ីមែល ឬ លេខទូរស័ព្ទ',
                hintText: '012 345 678 ឬ name@example.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _passCtrl,
                label: 'ពាក្យសម្ងាត់',
                hintText: 'យ៉ាងតិច ៨ តួអក្សរ',
                obscureText: _obscure,
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Checkbox(
                    value: _agreeTerms,
                    activeColor: AppColors.primary,
                    checkColor: AppColors.onPrimary,
                    onChanged: (v) => setState(() => _agreeTerms = v ?? true),
                  ),
                  Expanded(
                    child: Text(
                      'ខ្ញុំយល់ព្រមតាមលក្ខខណ្ឌប្រើប្រាស់ និងគោលការណ៍ឯកជនភាព',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppPillButton(
                label: 'បង្កើតគណនី',
                isLoading: _isLoading,
                onPressed: (_agreeTerms && !_isLoading) ? _submitRegister : null,
              ),
              const SizedBox(height: 20),
              Center(
                child: Wrap(
                  children: [
                    Text(
                      'មានគណនីរួចហើយមែនទេ? ',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'ចូលគណនី',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.accentText,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
