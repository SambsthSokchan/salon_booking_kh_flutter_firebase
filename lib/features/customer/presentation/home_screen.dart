import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/salon_card.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(appDataProvider);
    final filter = ref.watch(salonFilterProvider);
    final salons = ref.watch(filteredSalonsProvider);
    final user = data.currentUser;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l10n.greetingHello}, ${user?.name ?? 'សុខ ចន្ទ្រា'}',
                                style: AppTypography.headlineLarge,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: AppColors.accentText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ភ្នំពេញ • ${user?.district ?? 'បឹងកេងកង ១'}',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.accentText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              context.push('/customer/notifications'),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surfaceContainer,
                            side: const BorderSide(color: AppColors.outline),
                          ),
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => context.push('/customer/messages'),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surfaceContainer,
                            side: const BorderSide(color: AppColors.outline),
                          ),
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Search + Filter trigger
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => context.go('/customer/explore'),
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusInput),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusInput,
                                ),
                                border: Border.all(color: AppColors.inputBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.onSurfaceMuted,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.labelSearchSalon,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => context.push('/customer/filter'),
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusInput),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius:
                                  BorderRadius.circular(AppColors.radiusInput),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.onPrimarySoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Promo banner
                    InkWell(
                      onTap: () => context.push('/customer/vouchers'),
                      borderRadius: BorderRadius.circular(AppColors.radiusXl),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primarySoft, Color(0xFFFBE9EE)],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusXl),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppColors.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      'ប្រូម៉ូសិនពិសេស • WELCOME20',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.accentText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'បញ្ចុះតម្លៃ 20% ការកក់លើកដំបូង',
                                    style: AppTypography.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'ទទួលយកប័ណ្ណបញ្ចុះតម្លៃ និងពិន្ទុសន្សំភ្លាមៗ',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.local_offer_rounded,
                              size: 40,
                              color: AppColors.onPrimarySoft,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Categories
                    Text('ប្រភេទសេវាកម្ម', style: AppTypography.titleMedium),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kServiceCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = kServiceCategories[index];
                    final selected = filter.category == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) {
                        ref.read(salonFilterProvider.notifier).state =
                            filter.copyWith(category: cat);
                      },
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ហាងពេញនិយមនៅភ្នំពេញ', style: AppTypography.titleLarge),
                    TextButton.icon(
                      onPressed: () => context.push('/customer/map'),
                      icon: const Icon(
                        Icons.map_outlined,
                        size: 18,
                        color: AppColors.accentText,
                      ),
                      label: Text(
                        'ផែនទី',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: salons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final salon = salons[index];
                  final isFav = data.favoriteSalonIds.contains(salon.id);
                  return SalonCard(
                    salon: salon,
                    isFavorite: isFav,
                    onToggleFavorite: () => ref
                        .read(appDataProvider.notifier)
                        .toggleFavorite(salon.id),
                    onTap: () => context.push('/customer/salon/${salon.id}'),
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
