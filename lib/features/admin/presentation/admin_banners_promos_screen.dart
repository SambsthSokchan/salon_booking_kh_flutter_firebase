import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminBannersPromosScreen extends ConsumerStatefulWidget {
  const AdminBannersPromosScreen({super.key});

  @override
  ConsumerState<AdminBannersPromosScreen> createState() =>
      _AdminBannersPromosScreenState();
}

class _AdminBannersPromosScreenState
    extends ConsumerState<AdminBannersPromosScreen> {
  final _bannerCtrl = TextEditingController();

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(appDataProvider).banners;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បដា និងប្រូម៉ូសិនប្រព័ន្ធ'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _bannerCtrl,
            label: 'ចំណងជើងបដាថ្មី',
            hintText: 'ឧ. ប្រូម៉ូសិនចូលឆ្នាំខ្មែរ 30% Off',
          ),
          const SizedBox(height: 12),
          AppPillButton(
            label: 'បង្ហោះបដាថ្មី',
            onPressed: () {
              ref.read(appDataProvider.notifier).addBanner(_bannerCtrl.text);
              _bannerCtrl.clear();
            },
          ),
          const SizedBox(height: 22),
          Text('បដាដែលកំពុងបង្ហាញ (${banners.length})',
              style: AppTypography.titleLarge),
          const SizedBox(height: 10),
          ...banners.map(
            (b) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Text(b, style: AppTypography.titleMedium),
            ),
          ),
        ],
      ),
    );
  }
}
