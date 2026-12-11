import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_user.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminPlatformSettingsScreen extends ConsumerStatefulWidget {
  const AdminPlatformSettingsScreen({super.key});

  @override
  ConsumerState<AdminPlatformSettingsScreen> createState() =>
      _AdminPlatformSettingsScreenState();
}

class _AdminPlatformSettingsScreenState
    extends ConsumerState<AdminPlatformSettingsScreen> {
  late TextEditingController _commCtrl;

  @override
  void initState() {
    super.initState();
    _commCtrl = TextEditingController(
      text: '${ref.read(appDataProvider).platformCommissionPercent}',
    );
  }

  @override
  void dispose() {
    _commCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ការកំណត់ប្រព័ន្ធ'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _commCtrl,
            label: 'កម្រៃជើងសាប្រព័ន្ធ (%)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          AppPillButton(
            label: 'រក្សាទុកការកំណត់',
            onPressed: () {
              final pct = int.tryParse(_commCtrl.text.trim()) ?? 10;
              ref
                  .read(appDataProvider.notifier)
                  .updatePlatformCommission(pct);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានរក្សាទុកការកំណត់ប្រព័ន្ធ!')),
              );
            },
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 24),
            Text('ប្តូរតួនាទីសាកល្បង (Debug)', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppPillButton(
                    label: 'អតិថិជន',
                    variant: AppPillButtonVariant.soft,
                    onPressed: () {
                      ref
                          .read(appDataProvider.notifier)
                          .loginAsRole(UserRole.customer);
                      context.go('/customer/home');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppPillButton(
                    label: 'ម្ចាស់ហាង',
                    variant: AppPillButtonVariant.outlined,
                    onPressed: () {
                      ref
                          .read(appDataProvider.notifier)
                          .loginAsRole(UserRole.owner);
                      context.go('/owner/dashboard');
                    },
                  ),
                ),
              ],
            ),
          ],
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
    );
  }
}
