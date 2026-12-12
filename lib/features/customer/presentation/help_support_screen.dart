import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'តើខ្ញុំអាចបោះបង់ ឬប្តូរពេលណាត់ជួបដោយរបៀបណា?',
        'បើក ការកក់របស់ខ្ញុំ ចុច មើលព័ត៌មាន លម្អិត ហើយជ្រើសរើស បោះបង់ ឬ ប្តូរពេល យ៉ាងតិច ២ ម៉ោងមុនពេលណាត់ជួប។'
      ),
      (
        'តើខ្ញុំអាចទូទាត់តាម KHQR ឬសាច់ប្រាក់នៅហាងបានទេ?',
        'បាន! អ្នកអាចស្កេនកូដ KHQR តាម Bakong ឬ ABA Mobile ពេលកក់ ឬជ្រើសរើសទូទាត់នៅហាងផ្ទាល់។'
      ),
      (
        'តើខ្ញុំប្រើកូដប្រូម៉ូសិនដោយរបៀបណា?',
        'បញ្ចូលកូដប្រូម៉ូសិននៅទំព័រទូទាត់ប្រាក់ មុនពេលបញ្ជាក់ការកក់របស់អ្នក។'
      ),
      (
        'តើខ្ញុំចុះឈ្មោះហាងរបស់ខ្ញុំលើ SalonBooking ដោយរបៀបណា?',
        'ចូលទៅកាន់ គណនី > ក្លាយជាម្ចាស់ហាង (ចុះឈ្មោះហាង) ហើយបំពេញព័ត៌មានហាងរបស់អ្នកដើម្បីដាក់ស្នើអនុម័ត។'
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ជំនួយ និងការគាំទ្រ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: _QuickContactCard(
                  icon: Icons.chat_outlined,
                  title: 'ជជែកផ្ទាល់',
                  subtitle: 'ឆ្លើយតបក្នុង ៥ នាទី',
                  onTap: () => context.push('/customer/messages'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickContactCard(
                  icon: Icons.call_outlined,
                  title: 'ហៅមកយើង',
                  subtitle: '023 888 999',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('លេខទូរស័ព្ទគាំទ្រ៖ 023 888 999'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              side: const BorderSide(color: AppColors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/customer/support-ticket'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_note_rounded,
                        color: AppColors.onPrimarySoft,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ផ្ញើសំណើជំនួយ', style: AppTypography.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            'រាយការណ៍បញ្ហាការកក់ KHQR ឬគណនី',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              side: const BorderSide(color: AppColors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/owner/register'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.onPrimarySoft,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ក្លាយជាម្ចាស់ហាង (ចុះឈ្មោះហាង)',
                            style: AppTypography.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ដាក់ស្នើហាងរបស់អ្នកដើម្បីចាប់ផ្តើមទទួលការកក់',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text('សំណួរដែលសួរញឹកញាប់', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: Column(
                children: [
                  for (var i = 0; i < faqs.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.outline),
                    ExpansionTile(
                      initiallyExpanded: i == 0,
                      iconColor: AppColors.accentText,
                      collapsedIconColor: AppColors.onSurfaceMuted,
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: Text(
                        faqs[i].$1,
                        style: AppTypography.titleMedium,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              faqs[i].$2,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'លក្ខខណ្ឌប្រើប្រាស់ · គោលការណ៍ឯកជនភាព · v1.0.0',
            textAlign: TextAlign.center,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickContactCard extends StatelessWidget {
  const _QuickContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
        side: const BorderSide(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.onPrimarySoft, size: 22),
              ),
              const SizedBox(height: 10),
              Text(title, style: AppTypography.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
