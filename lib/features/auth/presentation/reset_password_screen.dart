import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  void dispose() {
    _pass1.dispose();
    _pass2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ពាក្យសម្ងាត់ថ្មី'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('បង្កើតពាក្យសម្ងាត់ថ្មី', style: AppTypography.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'សូមបញ្ចូលពាក្យសម្ងាត់ថ្មីដែលមានសុវត្ថិភាពសម្រាប់គណនីរបស់អ្នក។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _pass1,
                label: 'ពាក្យសម្ងាត់ថ្មី',
                hintText: 'យ៉ាងតិច ៨ តួអក្សរ',
                obscureText: true,
                prefixIcon: Icons.lock_outline_rounded,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _pass2,
                label: 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី',
                hintText: 'បញ្ចូលពាក្យសម្ងាត់ម្តងទៀត',
                obscureText: true,
                prefixIcon: Icons.lock_outline_rounded,
              ),
              const Spacer(),
              AppPillButton(
                label: 'រក្សាទុក និងចូលគណនី',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('បានផ្លាស់ប្តូរពាក្យសម្ងាត់ដោយជោគជ័យ!'),
                    ),
                  );
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
