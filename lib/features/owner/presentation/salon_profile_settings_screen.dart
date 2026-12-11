import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_user.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';

class SalonProfileSettingsScreen extends ConsumerWidget {
  const SalonProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('ការកំណត់ហាង', style: AppTypography.headlineLarge),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(salon.nameKm, style: AppTypography.titleLarge),
                  const SizedBox(height: 4),
                  Text('${salon.addressKm} • ${salon.district}',
                      style: AppTypography.bodySmall),
                  const SizedBox(height: 4),
                  Text('KHQR: ${salon.khqrAccountId}',
                      style: AppTypography.mono(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SettingTile(
              icon: Icons.access_time_rounded,
              title: 'ម៉ោងធ្វើការប្រចាំសប្តាហ៍',
              onTap: () => context.push('/owner/settings/hours'),
            ),
            _SettingTile(
              icon: Icons.group_add_outlined,
              title: 'គ្រប់គ្រងបុគ្គលិក និងជាង',
              onTap: () => context.push('/owner/settings/staff'),
            ),
            _SettingTile(
              icon: Icons.photo_library_outlined,
              title: 'គ្រប់គ្រងរូបភាពស្នាដៃហាង',
              onTap: () => context.push('/owner/settings/gallery'),
            ),
            _SettingTile(
              icon: Icons.analytics_outlined,
              title: 'វិភាគចំណូលហាង',
              onTap: () => context.push('/owner/analytics'),
            ),
            _SettingTile(
              icon: Icons.qr_code_2_rounded,
              title: 'ដកប្រាក់តាម KHQR',
              onTap: () => context.push('/owner/payout-khqr'),
            ),
            _SettingTile(
              icon: Icons.receipt_long_outlined,
              title: 'ប្រវត្តិការដកប្រាក់',
              onTap: () => context.push('/owner/payout-history'),
            ),
            _SettingTile(
              icon: Icons.local_offer_outlined,
              title: 'បង្កើតប្រូម៉ូសិនថ្មី',
              onTap: () => context.push('/owner/promotions/create'),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 14),
              AppPillButton(
                label: 'ប្តូរទៅអតិថិជន (Debug)',
                variant: AppPillButtonVariant.soft,
                onPressed: () {
                  ref
                      .read(appDataProvider.notifier)
                      .loginAsRole(UserRole.customer);
                  context.go('/customer/home');
                },
              ),
            ],
            const SizedBox(height: 12),
            AppPillButton(
              label: 'ចាកចេញពីគណនី',
              variant: AppPillButtonVariant.danger,
              onPressed: () {
                ref.read(appDataProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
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
