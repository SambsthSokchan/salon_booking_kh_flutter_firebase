import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminPlatformSettingsScreen extends ConsumerStatefulWidget {
  const AdminPlatformSettingsScreen({super.key});

  @override
  ConsumerState<AdminPlatformSettingsScreen> createState() =>
      _AdminPlatformSettingsScreenState();
}

class _AdminPlatformSettingsScreenState
    extends ConsumerState<AdminPlatformSettingsScreen> {
  late TextEditingController _rateCtrl;
  late TextEditingController _commCtrl;
  bool _autoApproveVerified = false;
  bool _enableKhqr = true;

  @override
  void initState() {
    super.initState();
    _rateCtrl = TextEditingController(text: '4000');
    _commCtrl = TextEditingController(
      text: '${ref.read(appDataProvider).platformCommissionPercent}',
    );
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _commCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ការកំណត់ប្រព័ន្ធ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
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
                Text(
                  'រូបិយប័ណ្ណ និងកម្រៃជើងសារ',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'អត្រាប្តូរប្រាក់ USD ទៅ KHR',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 108,
                      child: TextField(
                        controller: _rateCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTypography.mono(fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          suffixText: '៛',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceContainer,
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusInput),
                            borderSide:
                                const BorderSide(color: AppColors.outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusInput),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'កម្រៃជើងសារប្រព័ន្ធ (%)',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 108,
                      child: TextField(
                        controller: _commCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTypography.mono(fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          suffixText: '%',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceContainer,
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusInput),
                            borderSide:
                                const BorderSide(color: AppColors.outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusInput),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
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
                Text('វិធានប្រព័ន្ធ', style: AppTypography.titleLarge),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'អនុម័តហាងដែលបានផ្ទៀងផ្ទាត់ដោយស្វ័យប្រវត្តិ',
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                    Switch(
                      value: _autoApproveVerified,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) =>
                          setState(() => _autoApproveVerified = v),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'បើកការទូទាត់តាម KHQR',
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                    Switch(
                      value: _enableKhqr,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setState(() => _enableKhqr = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPillButton(
                label: 'រក្សាទុកការកំណត់',
                expanded: false,
                onPressed: () {
                  final pct = int.tryParse(_commCtrl.text.trim()) ?? 10;
                  ref
                      .read(appDataProvider.notifier)
                      .updatePlatformCommission(pct);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('បានរក្សាទុកការកំណត់ប្រព័ន្ធ!'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              AppPillButton(
                label: 'ចាកចេញពីគណនីអ្នកគ្រប់គ្រង',
                expanded: false,
                variant: AppPillButtonVariant.outlined,
                onPressed: () {
                  ref.read(appDataProvider.notifier).logout();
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
