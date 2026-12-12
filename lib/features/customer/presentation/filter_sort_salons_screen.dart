import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';

class FilterSortSalonsScreen extends ConsumerStatefulWidget {
  const FilterSortSalonsScreen({super.key});

  @override
  ConsumerState<FilterSortSalonsScreen> createState() =>
      _FilterSortSalonsScreenState();
}

class _FilterSortSalonsScreenState
    extends ConsumerState<FilterSortSalonsScreen> {
  late SalonFilterState _draft;
  RangeValues _priceRange = const RangeValues(5, 35);

  @override
  void initState() {
    super.initState();
    _draft = ref.read(salonFilterProvider);
    _priceRange = switch (_draft.priceTier) {
      r'$' => const RangeValues(5, 15),
      r'$$' => const RangeValues(15, 35),
      r'$$$' => const RangeValues(35, 60),
      _ => const RangeValues(5, 35),
    };
  }

  void _updatePriceRange(RangeValues values) {
    setState(() {
      _priceRange = values;
      if (values.start <= 5 && values.end >= 45) {
        _draft = _draft.copyWith(clearPriceTier: true);
      } else if (values.end <= 20) {
        _draft = _draft.copyWith(priceTier: r'$');
      } else if (values.start >= 30) {
        _draft = _draft.copyWith(priceTier: r'$$$');
      } else if (values.end <= 40) {
        _draft = _draft.copyWith(priceTier: r'$$');
      } else {
        _draft = _draft.copyWith(clearPriceTier: true);
      }
    });
  }

  int _matchingSalonCount(List<Salon> salons) {
    return salons.where((s) {
      if (s.status != SalonApprovalStatus.approved) return false;
      if (_draft.district != 'ទាំងអស់' && s.district != _draft.district) {
        return false;
      }
      if (_draft.category != 'ទាំងអស់' &&
          !s.categories.contains(_draft.category)) {
        return false;
      }
      if (_draft.priceTier != null && s.priceTier != _draft.priceTier) {
        return false;
      }
      if (s.rating < _draft.minRating) return false;
      return true;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final salons = ref.watch(appDataProvider).salons;
    final matchingCount = _matchingSalonCount(salons);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: AppColors.surfaceContainer,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.outline),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/customer/explore');
                        }
                      },
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'តម្រង និង តម្រៀប',
                      style: AppTypography.headlineMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _draft = const SalonFilterState();
                        _priceRange = const RangeValues(5, 35);
                      });
                    },
                    child: Text(
                      'កំណត់ឡើងវិញ',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.accentText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Text('តម្រៀបតាម', style: AppTypography.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: [
                      ('popular', 'ណែនាំ'),
                      ('price_low', 'តម្លៃ៖ ទាបទៅខ្ពស់'),
                      ('rating', 'វាយតម្លៃខ្ពស់បំផុត'),
                      ('distance', 'ជិតបំផុត'),
                    ].map((item) {
                      return _FilterPillChip(
                        label: item.$2,
                        selected: _draft.sortBy == item.$1,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(sortBy: item.$1),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('ទីតាំង (ភ្នំពេញ)', style: AppTypography.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: kPhnomPenhDistricts.map((d) {
                      final label = d == 'ទាំងអស់' ? 'គ្រប់តំបន់' : d;
                      return _FilterPillChip(
                        label: label,
                        selected: _draft.district == d,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(district: d),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ចន្លោះតម្លៃ', style: AppTypography.titleMedium),
                      Text(
                        '\$${_priceRange.start.round()} – \$${_priceRange.end.round()}',
                        style: AppTypography.mono(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 60,
                    divisions: 12,
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.outline,
                    onChanged: _updatePriceRange,
                  ),
                  const SizedBox(height: 20),
                  Text('ការវាយតម្លៃអប្បបរមា', style: AppTypography.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: [
                      (0.0, 'ទាំងអស់'),
                      (4.0, '4.0 ★'),
                      (4.5, '4.5 ★'),
                      (4.8, '4.8 ★'),
                    ].map((r) {
                      return _FilterPillChip(
                        label: r.$2,
                        selected: (_draft.minRating - r.$1).abs() < 0.05,
                        onTap: () => setState(
                          () => _draft = _draft.copyWith(minRating: r.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: AppPillButton(
            label: 'បង្ហាញ $matchingCount ហាង',
            onPressed: () {
              ref.read(salonFilterProvider.notifier).state = _draft;
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/customer/explore');
              }
            },
          ),
        ),
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
