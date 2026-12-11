import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/salon_card.dart';

class ExploreSalonsScreen extends ConsumerWidget {
  const ExploreSalonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(salonFilterProvider);
    final salons = ref.watch(filteredSalonsProvider);
    final favs = ref.watch(appDataProvider).favoriteSalonIds;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ស្វែងរកហាងកាត់សក់', style: AppTypography.headlineLarge),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.push('/customer/map'),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surfaceContainer,
                              side: const BorderSide(color: AppColors.outline),
                            ),
                            icon: const Icon(Icons.map_outlined),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => context.push('/customer/filter'),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primarySoft,
                            ),
                            icon: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.onPrimarySoft,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    hintText: l10n.labelSearchSalon,
                    prefixIcon: Icons.search_rounded,
                    onChanged: (q) {
                      ref.read(salonFilterProvider.notifier).state =
                          filter.copyWith(query: q);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: kPhnomPenhDistricts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final d = kPhnomPenhDistricts[index];
                  final selected = filter.district == d;
                  return ChoiceChip(
                    label: Text(d),
                    selected: selected,
                    onSelected: (_) {
                      ref.read(salonFilterProvider.notifier).state =
                          filter.copyWith(district: d);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: salons.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppColors.onSurfaceMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'រកមិនឃើញហាងដែលត្រូវគ្នាទេ',
                              style: AppTypography.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: () {
                                ref.read(salonFilterProvider.notifier).state =
                                    const SalonFilterState();
                              },
                              child: const Text('សម្អាតតម្រងទាំងអស់'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: salons.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final salon = salons[index];
                        return SalonCard(
                          salon: salon,
                          isFavorite: favs.contains(salon.id),
                          onToggleFavorite: () => ref
                              .read(appDataProvider.notifier)
                              .toggleFavorite(salon.id),
                          onTap: () =>
                              context.push('/customer/salon/${salon.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
