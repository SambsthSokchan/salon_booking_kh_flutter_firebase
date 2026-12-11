import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_user.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_pill_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('គណនីរបស់ខ្ញុំ', style: AppTypography.headlineLarge),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(
                      Icons.person_rounded,
                      size: 30,
                      color: AppColors.onPrimarySoft,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'សុខ ចន្ទ្រា',
                          style: AppTypography.titleLarge,
                        ),
                        Text(
                          user?.phone ?? '012 889 456',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/customer/profile/edit'),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Language Toggle
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language_rounded,
                          color: AppColors.accentText),
                      const SizedBox(width: 10),
                      Text(l10n.labelLanguage, style: AppTypography.titleMedium),
                    ],
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'km', label: Text('ខ្មែរ')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (sel) {
                      ref.read(localeProvider.notifier).state =
                          Locale(sel.first);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _ProfileTile(
              icon: Icons.favorite_border_rounded,
              title: 'ហាងដែលចូលចិត្ត',
              onTap: () => context.push('/customer/favorites'),
            ),
            _ProfileTile(
              icon: Icons.loyalty_outlined,
              title: 'ពិន្ទុសន្សំ និងរង្វាន់ (${user?.loyaltyPoints ?? 420} pts)',
              onTap: () => context.push('/customer/loyalty'),
            ),
            _ProfileTile(
              icon: Icons.local_offer_outlined,
              title: 'ប័ណ្ណបញ្ចុះតម្លៃ',
              onTap: () => context.push('/customer/vouchers'),
            ),
            _ProfileTile(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'សារជជែកជាមួយហាង',
              onTap: () => context.push('/customer/messages'),
            ),
            _ProfileTile(
              icon: Icons.notifications_none_rounded,
              title: 'ការជូនដំណឹង',
              onTap: () => context.push('/customer/notifications'),
            ),
            _ProfileTile(
              icon: Icons.help_outline_rounded,
              title: 'ជំនួយ និងគាំទ្រ',
              onTap: () => context.push('/customer/help'),
            ),
            _ProfileTile(
              icon: Icons.add_business_outlined,
              title: 'ស្នើសុំបន្ថែមហាងថ្មី',
              onTap: () => context.push('/customer/request-salon'),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 16),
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
                      l10n.labelDebugRoleSwitcher,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.accentText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AppPillButton(
                            label: 'ម្ចាស់ហាង',
                            variant: AppPillButtonVariant.soft,
                            onPressed: () {
                              ref
                                  .read(appDataProvider.notifier)
                                  .loginAsRole(UserRole.owner);
                              context.go('/owner/dashboard');
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppPillButton(
                            label: 'Admin',
                            variant: AppPillButtonVariant.outlined,
                            onPressed: () {
                              ref
                                  .read(appDataProvider.notifier)
                                  .loginAsRole(UserRole.admin);
                              context.go('/admin/approvals');
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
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

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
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
