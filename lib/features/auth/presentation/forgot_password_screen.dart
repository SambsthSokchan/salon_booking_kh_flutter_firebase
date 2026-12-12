import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../data/firebase_auth_repository.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _identifierCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final identifier = _identifierCtrl.text.trim();
    if (identifier.isEmpty) {
      _showMessage('សូមបញ្ចូលអ៊ីមែល ឬលេខទូរស័ព្ទរបស់អ្នក');
      return;
    }

    final isEmail = FirebaseAuthRepository.isEmailIdentifier(identifier);
    if (isEmail) {
      final emailValid =
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(identifier);
      if (!emailValid) {
        _showMessage('សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ');
        return;
      }

      if (AppConfig.useMockData) {
        _showMessage('បានផ្ញើតំណកំណត់ពាក្យសម្ងាត់ឡើងវិញទៅអ៊ីមែលរបស់អ្នក (Mock)');
        context.push('/reset-password');
        return;
      }

      setState(() => _isLoading = true);
      final error = await ref
          .read(firebaseAuthRepositoryProvider)
          .sendPasswordResetEmail(identifier);
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (error != null) {
        _showMessage(error);
        return;
      }
      _showMessage('បានផ្ញើតំណកំណត់ពាក្យសម្ងាត់ឡើងវិញទៅអ៊ីមែលរបស់អ្នកហើយ!');
      context.go('/login');
      return;
    }

    final digitsOnly = identifier.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 8) {
      _showMessage('សូមបញ្ចូលអ៊ីមែល ឬលេខទូរស័ព្ទឱ្យបានត្រឹមត្រូវ');
      return;
    }
    context.push('/verify-otp');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ភ្លេចពាក្យសម្ងាត់'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_reset_rounded,
                  color: AppColors.onPrimarySoft,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'កំណត់ពាក្យសម្ងាត់ឡើងវិញ',
                style: AppTypography.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'បញ្ចូលអ៊ីមែល ឬលេខទូរស័ព្ទរបស់អ្នក ដើម្បីកំណត់ពាក្យសម្ងាត់ឡើងវិញ។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _identifierCtrl,
                label: 'អ៊ីមែល ឬ លេខទូរស័ព្ទ',
                hintText: '012 345 678 ឬ name@example.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.alternate_email_rounded,
              ),
              const Spacer(),
              AppPillButton(
                label: 'បន្ត',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
