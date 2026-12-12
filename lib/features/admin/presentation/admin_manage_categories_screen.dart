import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminManageCategoriesScreen extends ConsumerStatefulWidget {
  const AdminManageCategoriesScreen({super.key});

  @override
  ConsumerState<AdminManageCategoriesScreen> createState() =>
      _AdminManageCategoriesScreenState();
}

class _AdminManageCategoriesScreenState
    extends ConsumerState<AdminManageCategoriesScreen> {
  final Set<String> _disabledCategories = {};

  IconData _iconFor(String cat) {
    if (cat.contains('កាត់') || cat.contains('សក់')) {
      return Icons.content_cut_rounded;
    }
    if (cat.contains('ក្រចក')) return Icons.back_hand_outlined;
    if (cat.contains('ស្ប៉ា') || cat.contains('ម៉ាស្សា')) {
      return Icons.spa_outlined;
    }
    if (cat.contains('មុខ')) return Icons.face_retouching_natural_outlined;
    return Icons.category_outlined;
  }

  String _subtitleFor(String cat) {
    if (cat == 'កាត់សក់') return 'Hair Cut';
    if (cat == 'ធ្វើក្រចក') return 'Nails';
    if (cat.contains('ស្ប៉ា')) return 'Spa & Massage';
    if (cat == 'ថែរក្សាមុខ') return 'Facial Care';
    if (cat == 'តុបតែងមុខ') return 'Makeup';
    if (cat == 'លាបពណ៌សក់') return 'Hair Color';
    return 'Service Category';
  }

  void _showAddDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បន្ថែមប្រភេទសេវាកម្ម'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'ឈ្មោះប្រភេទសេវាកម្ម',
            hintText: 'ឧ. តរោមភ្នែក',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) {
                ref.read(appDataProvider.notifier).addCategory(text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('បន្ថែម'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(String cat) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(cat),
        content: const Text('តើអ្នកចង់លុបប្រភេទសេវាកម្មនេះចេញមែនទេ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(appDataProvider.notifier).removeCategory(cat);
              Navigator.pop(ctx);
            },
            child: const Text('លុបចេញ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(appDataProvider).categories;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ប្រភេទសេវាកម្ម',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppColors.radiusPill),
                onTap: _showAddDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Text(
                    '+ បន្ថែម',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'គ្រប់គ្រងប្រភេទសេវាកម្មដែលបង្ហាញលើទំព័រដើម (EN / KM)',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 16),
          ...categories.map((cat) {
            final enabled = !_disabledCategories.contains(cat);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconFor(cat),
                      size: 20,
                      color: AppColors.onPrimarySoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat, style: AppTypography.titleMedium),
                        Text(
                          _subtitleFor(cat),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: enabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) {
                      setState(() {
                        if (v) {
                          _disabledCategories.remove(cat);
                        } else {
                          _disabledCategories.add(cat);
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _showEditDialog(cat),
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
            );
          }),
        ],
      ),
    );
  }
}
