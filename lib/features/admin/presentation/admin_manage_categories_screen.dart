import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminManageCategoriesScreen extends ConsumerStatefulWidget {
  const AdminManageCategoriesScreen({super.key});

  @override
  ConsumerState<AdminManageCategoriesScreen> createState() =>
      _AdminManageCategoriesScreenState();
}

class _AdminManageCategoriesScreenState
    extends ConsumerState<AdminManageCategoriesScreen> {
  final _catCtrl = TextEditingController();

  @override
  void dispose() {
    _catCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(appDataProvider).categories;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'គ្រប់គ្រងប្រភេទសេវាកម្ម'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _catCtrl,
            label: 'បន្ថែមប្រភេទថ្មី',
            hintText: 'ឧ. ថែរក្សារោមភ្នែក',
          ),
          const SizedBox(height: 12),
          AppPillButton(
            label: 'បន្ថែមប្រភេទ',
            onPressed: () {
              ref.read(appDataProvider.notifier).addCategory(_catCtrl.text);
              _catCtrl.clear();
            },
          ),
          const SizedBox(height: 22),
          Text('ប្រភេទបច្ចុប្បន្ន (${categories.length})',
              style: AppTypography.titleLarge),
          const SizedBox(height: 10),
          ...categories.map(
            (cat) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: ListTile(
                title: Text(cat, style: AppTypography.titleMedium),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error),
                  onPressed: () =>
                      ref.read(appDataProvider.notifier).removeCategory(cat),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
