import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon_service.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_image.dart';
import '../../../shared/widgets/app_pill_button.dart';

class ManageServicesScreen extends ConsumerStatefulWidget {
  const ManageServicesScreen({super.key});

  @override
  ConsumerState<ManageServicesScreen> createState() =>
      _ManageServicesScreenState();
}

class _ManageServicesScreenState extends ConsumerState<ManageServicesScreen> {
  String _selectedCat = 'ទាំងអស់';

  static const _filterTabs = [
    ('ទាំងអស់', 'ទាំងអស់'),
    ('សក់', 'សក់'),
    ('ក្រចក', 'ក្រចក'),
    ('មុខ', 'មុខ'),
    ('ស្ប៉ា', 'ស្ប៉ា'),
  ];

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final allServices = ref
        .watch(appDataProvider)
        .services
        .where((s) => s.salonId == salon.id)
        .toList();
    final services = _selectedCat == 'ទាំងអស់'
        ? allServices
        : allServices
            .where(
              (s) =>
                  s.categoryKm.contains(_selectedCat) ||
                  s.nameKm.contains(_selectedCat),
            )
            .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('គ្រប់គ្រងសេវាកម្ម', style: AppTypography.headlineLarge),
                Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: () => context.push('/owner/services/edit'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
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
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filterTabs.map((tab) {
                  final selected = _selectedCat == tab.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Material(
                      color: selected
                          ? AppColors.primary
                          : AppColors.surfaceContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        side: BorderSide(
                          color: selected
                              ? AppColors.primary
                              : AppColors.outline,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => setState(() => _selectedCat = tab.$1),
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            tab.$2,
                            style: AppTypography.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (services.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.content_cut_rounded,
                        color: AppColors.onPrimarySoft,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'មិនទាន់មានសេវាកម្មនៅឡើយទេ',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ចុច + បន្ថែម ដើម្បីបង្កើតសេវាកម្មដំបូងរបស់ហាងអ្នក។',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...services.map(
                (srv) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      if (srv.imageUrl.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusInput),
                          child: AppImage(
                            src: srv.imageUrl,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(srv.nameKm, style: AppTypography.titleLarge),
                            const SizedBox(height: 2),
                            Text(
                              '${srv.durationMinutes} នាទី',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  CurrencyFormatter.formatUsd(srv.priceUsd),
                                  style: AppTypography.mono(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentText,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  CurrencyFormatter.formatKhr(srv.priceUsd),
                                  style: AppTypography.mono(
                                    fontSize: 12,
                                    color: AppColors.accentText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Switch(
                            value: srv.isActive,
                            activeThumbColor: AppColors.primary,
                            onChanged: (v) {
                              ref.read(appDataProvider.notifier).upsertService(
                                    srv.copyWith(isActive: v),
                                  );
                            },
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () => context.push(
                              '/owner/services/edit?serviceId=${srv.id}',
                            ),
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
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: AppPillButton(
                label: 'ប្រូម៉ូសិន',
                expanded: false,
                onPressed: () => context.push('/owner/promotions/create'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
