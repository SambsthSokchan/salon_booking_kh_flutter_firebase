import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminBannersPromosScreen extends ConsumerStatefulWidget {
  const AdminBannersPromosScreen({super.key});

  @override
  ConsumerState<AdminBannersPromosScreen> createState() =>
      _AdminBannersPromosScreenState();
}

class _AdminBannersPromosScreenState
    extends ConsumerState<AdminBannersPromosScreen> {
  final Set<String> _disabledPromos = {};

  void _showAddBannerDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បន្ថែមផ្ទាំងផ្សាយថ្មី'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'ចំណងជើងផ្ទាំងផ្សាយ',
            hintText: 'ឧ. បញ្ចុះតម្លៃ 20% សម្រាប់ការម៉ាស្សាមុខ',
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
                ref.read(appDataProvider.notifier).addBanner(text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('បន្ថែម'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final banners = data.banners;
    final promos = data.promotions;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ផ្ទាំងផ្សាយ និងប្រូម៉ូសិន',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppColors.radiusPill),
                onTap: _showAddBannerDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Text(
                    '+ ថ្មី',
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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text('ផ្ទាំងផ្សាយទំព័រដើម', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          ...banners.map(
            (b) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b,
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'បង្ហាញលើទំព័រដើម',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppColors.radiusPill),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('កំពុងបង្ហាញ៖ $b')),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Text(
                          'កែសម្រួល',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('ប័ណ្ណបញ្ចុះតម្លៃប្រព័ន្ធ', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          ...promos.map((p) {
            final enabled = !_disabledPromos.contains(p.id);
            final discountText = p.discountPercent > 0
                ? 'បញ្ចុះ ${p.discountPercent}%'
                : 'បញ្ចុះ \$${p.maxDiscountUsd.toStringAsFixed(0)}';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              p.code,
                              style: AppTypography.titleMedium.copyWith(
                                color: AppColors.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusPill,
                                ),
                              ),
                              child: Text(
                                discountText,
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.onPrimarySoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${p.titleKm} · ${p.validUntilLabel}',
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
                          _disabledPromos.remove(p.id);
                        } else {
                          _disabledPromos.add(p.id);
                        }
                      });
                    },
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
