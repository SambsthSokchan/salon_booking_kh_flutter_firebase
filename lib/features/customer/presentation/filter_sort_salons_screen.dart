import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class FilterSortSalonsScreen extends ConsumerStatefulWidget {
  const FilterSortSalonsScreen({super.key});

  @override
  ConsumerState<FilterSortSalonsScreen> createState() =>
      _FilterSortSalonsScreenState();
}

class _FilterSortSalonsScreenState
    extends ConsumerState<FilterSortSalonsScreen> {
  late SalonFilterState _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(salonFilterProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'តម្រង និងការតម្រៀប',
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _draft = const SalonFilterState());
            },
            child: Text(
              'កំណត់ឡើងវិញ',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('តម្រៀបតាម', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ('popular', 'ពេញនិយមបំផុត'),
              ('rating', 'ពិន្ទុខ្ពស់បំផុត'),
              ('distance', 'ជិតអ្នកបំផុត'),
              ('price_low', 'តម្លៃសមរម្យ'),
            ].map((item) {
              return ChoiceChip(
                label: Text(item.$2),
                selected: _draft.sortBy == item.$1,
                onSelected: (_) =>
                    setState(() => _draft = _draft.copyWith(sortBy: item.$1)),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('ខណ្ឌនៅភ្នំពេញ', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kPhnomPenhDistricts.map((d) {
              return ChoiceChip(
                label: Text(d),
                selected: _draft.district == d,
                onSelected: (_) =>
                    setState(() => _draft = _draft.copyWith(district: d)),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('កម្រិតតម្លៃ', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              (null, 'ទាំងអស់'),
              (r'$', r'$ (សមរម្យ)'),
              (r'$$', r'$$ (មធ្យម)'),
              (r'$$$', r'$$$ (ប្រណីត)'),
            ].map((tier) {
              return ChoiceChip(
                label: Text(tier.$2),
                selected: _draft.priceTier == tier.$1,
                onSelected: (_) => setState(
                  () => _draft = tier.$1 == null
                      ? _draft.copyWith(clearPriceTier: true)
                      : _draft.copyWith(priceTier: tier.$1),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'ពិន្ទុវាយតម្លៃអប្បបរមា: ${_draft.minRating.toStringAsFixed(1)} ★',
            style: AppTypography.titleMedium,
          ),
          Slider(
            value: _draft.minRating,
            min: 0,
            max: 5,
            divisions: 10,
            activeColor: AppColors.primary,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(minRating: v)),
          ),
        ],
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
            label: 'អនុវត្តតម្រង',
            onPressed: () {
              ref.read(salonFilterProvider.notifier).state = _draft;
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
