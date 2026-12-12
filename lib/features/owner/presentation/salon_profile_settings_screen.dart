import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';

class SalonProfileSettingsScreen extends ConsumerWidget {
  const SalonProfileSettingsScreen({super.key});

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ព័ត៌មានហាង', style: AppTypography.headlineLarge),
                GestureDetector(
                  onTap: () => context.push('/owner/register'),
                  child: Text(
                    'កែសម្រួល',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.accentText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      size: 28,
                      color: AppColors.onPrimarySoft,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(salon.nameKm, style: AppTypography.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          '${salon.addressKm}, ${salon.district}, ភ្នំពេញ',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          salon.phone,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ម៉ោងធ្វើការ', style: AppTypography.titleLarge),
                      GestureDetector(
                        onTap: () => context.push('/owner/settings/hours'),
                        child: Text(
                          'កែសម្រួល',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.accentText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ចន្ទ – អាទិត្យ',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      Text(
                        '09:00 – 20:00',
                        style: AppTypography.mono(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Divider(height: 22, color: AppColors.outline),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ទទួលការកក់', style: AppTypography.bodyMedium),
                      Switch(
                        value: salon.isOpenNow,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) {
                          ref
                              .read(appDataProvider.notifier)
                              .updateSalonProfile(salon.copyWith(isOpenNow: v));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'បុគ្គលិក (${staff.length})',
                        style: AppTypography.titleLarge,
                      ),
                      GestureDetector(
                        onTap: () => context.push('/owner/settings/staff'),
                        child: Text(
                          '+ បន្ថែម',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.accentText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (staff.isEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'មិនទាន់មានបុគ្គលិកទេ។',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ] else
                    ...staff.map(
                      (st) => Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.primarySoft,
                              child: Text(
                                _initials(st.name),
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.onPrimarySoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    st.name,
                                    style: AppTypography.titleMedium,
                                  ),
                                  Text(
                                    st.roleKm,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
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
