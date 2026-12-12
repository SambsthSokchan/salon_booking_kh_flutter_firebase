import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_pill_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authStateProvider);
    final locale = ref.watch(localeProvider);
    final displayName = user?.name ?? 'សុខ ចន្ទ្រា';
    final email = user?.email ?? '';
    final phone = user?.phone ?? '';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    _initials(displayName),
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: AppTypography.headlineMedium),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          phone,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _GroupedProfileRow(
                    title: 'កែប្រែព័ត៌មានផ្ទាល់ខ្លួន',
                    onTap: () => context.push('/customer/profile/edit'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'ការកក់របស់ខ្ញុំ',
                    onTap: () => context.go('/customer/bookings'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'ហាងដែលចូលចិត្ត',
                    onTap: () => context.push('/customer/favorites'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'ប្រូម៉ូសិន និងប័ណ្ណបញ្ចុះតម្លៃ',
                    onTap: () => context.push('/customer/vouchers'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'រង្វាន់របស់ខ្ញុំ',
                    onTap: () => context.push('/customer/loyalty'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'ជំនួយ និងការគាំទ្រ',
                    onTap: () => context.push('/customer/help'),
                  ),
                  const Divider(height: 1, color: AppColors.outline),
                  _GroupedProfileRow(
                    title: 'ស្នើសុំបន្ថែមហាងថ្មី',
                    onTap: () => context.push('/customer/request-salon'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.labelLanguage, style: AppTypography.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _LanguagePillButton(
                          label: 'English',
                          selected: locale.languageCode == 'en',
                          onTap: () => ref.read(localeProvider.notifier).state =
                              const Locale('en'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LanguagePillButton(
                          label: 'ខ្មែរ',
                          selected: locale.languageCode == 'km',
                          onTap: () => ref.read(localeProvider.notifier).state =
                              const Locale('km'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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

class _GroupedProfileRow extends StatelessWidget {
  const _GroupedProfileRow({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: AppTypography.bodyLarge),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.onSurfaceMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePillButton extends StatelessWidget {
  const _LanguagePillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
