import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/app_user.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/firebase_auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierCtrl = TextEditingController(
    text: AppConfig.useMockData ? '012 889 456' : '',
  );
  final _passCtrl = TextEditingController(
    text: AppConfig.useMockData ? '••••••••' : '',
  );
  bool _obscure = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _navigateForRole(UserRole role) {
    switch (role) {
      case UserRole.customer:
        context.go('/customer/home');
      case UserRole.owner:
        context.go('/owner/dashboard');
      case UserRole.admin:
        context.go('/admin/approvals');
    }
  }

  void _signInAs(UserRole role) {
    ref.read(appDataProvider.notifier).loginAsRole(role);
    _navigateForRole(role);
  }

  Future<void> _submitLogin() async {
    final identifier = _identifierCtrl.text.trim();
    final password = _passCtrl.text;
    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលអ៊ីមែល ឬលេខទូរស័ព្ទ និងពាក្យសម្ងាត់'),
        ),
      );
      return;
    }

    if (AppConfig.useMockData) {
      final result = ref.read(appDataProvider.notifier).loginWithIdentifier(
            identifier: identifier,
            password: password,
          );
      if (result.error != null || result.user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error ?? 'ចូលគណនីមិនបានសម្រេច')),
        );
        return;
      }
      _navigateForRole(result.user!.role);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ref.read(firebaseAuthRepositoryProvider).loginWithIdentifier(
          identifier: identifier,
          password: password,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.error != null || result.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'ចូលគណនីមិនបានសម្រេច')),
      );
      return;
    }
    ref.read(appDataProvider.notifier).setCurrentUser(result.user!);
    _navigateForRole(result.user!.role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'ស្វាគមន៍ការត្រឡប់មកវិញ',
                style: AppTypography.displayLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'ចូលគណនីដើម្បីកក់ការណាត់ជួបបន្ទាប់របស់អ្នក។',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 28),
              AppTextField(
                controller: _identifierCtrl,
                label: 'អ៊ីមែល ឬ លេខទូរស័ព្ទ',
                hintText: '012 345 678 ឬ name@example.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _passCtrl,
                label: 'ពាក្យសម្ងាត់',
                hintText: 'បញ្ចូលពាក្យសម្ងាត់របស់អ្នក',
                obscureText: _obscure,
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.onSurfaceMuted,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: AppColors.primary,
                          checkColor: AppColors.onPrimary,
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? true),
                        ),
                        Text('ចងចាំខ្ញុំ', style: AppTypography.bodyMedium),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(
                      'ភ្លេចពាក្យសម្ងាត់?',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.accentText,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppPillButton(
                label: 'ចូលគណនី',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submitLogin,
              ),
              if (kDebugMode && AppConfig.useMockData) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ប្តូរតួនាទីសាកល្បង (Debug)',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.accentText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AppPillButton(
                              label: 'អតិថិជន',
                              variant: AppPillButtonVariant.soft,
                              onPressed: () => _signInAs(UserRole.customer),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppPillButton(
                              label: 'ម្ចាស់ហាង',
                              variant: AppPillButtonVariant.outlined,
                              onPressed: () => _signInAs(UserRole.owner),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppPillButton(
                              label: 'Admin',
                              variant: AppPillButtonVariant.outlined,
                              onPressed: () => _signInAs(UserRole.admin),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'ទើបតែប្រើប្រាស់ថ្មីមែនទេ? ',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: Text(
                        'ចុះឈ្មោះ',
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
