import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';

class AdminPlatformReportsScreen extends ConsumerWidget {
  const AdminPlatformReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final totalGmv = data.bookings.fold<double>(0, (s, b) => s + b.totalUsd);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('របាយការណ៍ប្រព័ន្ធ', style: AppTypography.headlineLarge),
                IconButton(
                  onPressed: () => context.push('/admin/settings'),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainer,
                    side: const BorderSide(color: AppColors.outline),
                  ),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusXl),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GMV ប្រព័ន្ធសរុប', style: AppTypography.bodySmall),
                  Text(
                    CurrencyFormatter.formatDual(totalGmv + 1240),
                    style: AppTypography.mono(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'កម្រៃជើងសា: ${data.platformCommissionPercent}% • ហាងសរុប: ${data.salons.length}',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('ឧបករណ៍គ្រប់គ្រងប្រព័ន្ធ', style: AppTypography.titleLarge),
            const SizedBox(height: 10),
            _AdminNavTile(
              icon: Icons.category_outlined,
              title: 'គ្រប់គ្រងប្រភេទសេវាកម្ម',
              onTap: () => context.push('/admin/categories'),
            ),
            _AdminNavTile(
              icon: Icons.campaign_outlined,
              title: 'បដា និងប្រូម៉ូសិនប្រព័ន្ធ',
              onTap: () => context.push('/admin/banners'),
            ),
            _AdminNavTile(
              icon: Icons.notifications_active_outlined,
              title: 'ផ្សព្វផ្សាយសេចក្តីជូនដំណឹង',
              onTap: () => context.push('/admin/announcements'),
            ),
            _AdminNavTile(
              icon: Icons.gavel_outlined,
              title: 'ករណីវិវាទ (${data.disputes.length})',
              onTap: () => context.push(
                '/admin/disputes/${data.disputes.first.id}',
              ),
            ),
            _AdminNavTile(
              icon: Icons.settings_outlined,
              title: 'ការកំណត់ប្រព័ន្ធ',
              onTap: () => context.push('/admin/settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  const _AdminNavTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
        border: Border.all(color: AppColors.outline),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.accentText),
        title: Text(title, style: AppTypography.bodyMedium),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
