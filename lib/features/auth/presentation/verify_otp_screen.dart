import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផ្ទៀងផ្ទាត់លេខកូដ OTP'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('បញ្ចូលលេខកូដ ៤ ខ្ទង់', style: AppTypography.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'យើងបានផ្ញើលេខកូដផ្ទៀងផ្ទាត់ទៅកាន់លេខ 012 889 456។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (i) {
                  return SizedBox(
                    width: 68,
                    child: TextField(
                      controller: _controllers[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: AppTypography.mono(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusInput),
                          borderSide:
                              const BorderSide(color: AppColors.inputBorder),
                        ),
                      ),
                      onChanged: (v) {
                        if (v.isNotEmpty && i < 3) {
                          FocusScope.of(context).nextFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('បានផ្ញើលេខកូដថ្មីម្តងទៀត!')),
                    );
                  },
                  child: Text(
                    'ផ្ញើលេខកូដម្តងទៀត',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.accentText,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              AppPillButton(
                label: 'ផ្ទៀងផ្ទាត់',
                onPressed: () => context.push('/reset-password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
