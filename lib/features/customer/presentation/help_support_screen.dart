import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'តើខ្ញុំអាចបង់ប្រាក់តាម KHQR យ៉ាងដូចម្តេច?',
        'ជ្រើសរើសសេវាកម្ម និងម៉ោងណាត់ បន្ទាប់មកស្កេនកូដ KHQR តាម Bakong ឬ ABA Mobile ហើយចុចបញ្ជាក់។'
      ),
      (
        'តើខ្ញុំអាចប្តូរម៉ោងណាត់បានទេ?',
        'បាន! ចូលទៅកាន់ ការកក់របស់ខ្ញុំ > ជ្រើសរើសការកក់ > ចុច ផ្លាស់ប្តូរម៉ោងណាត់។'
      ),
      (
        'តើហាងត្រូវប្រើពេលប៉ុន្មានដើម្បីបញ្ជាក់ការកក់?',
        'ជាទូទៅហាងនឹងបញ្ជាក់ការកក់របស់អ្នកក្នុងរយៈពេល ៥-១៥ នាទី។'
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ជំនួយ និងគាំទ្រ'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('សំណួរដែលសួរញឹកញាប់ (FAQ)', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          ...faqs.map(
            (f) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: ExpansionTile(
                title: Text(f.$1, style: AppTypography.titleMedium),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(f.$2, style: AppTypography.bodyMedium),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppPillButton(
            label: 'ផ្ញើសំណើជំនួយថ្មី',
            onPressed: () => context.push('/customer/support-ticket'),
          ),
        ],
      ),
    );
  }
}
