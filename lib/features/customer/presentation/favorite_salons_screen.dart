import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/salon_card.dart';

class FavoriteSalonsScreen extends ConsumerWidget {
  const FavoriteSalonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final favSalons = data.salons
        .where((s) => data.favoriteSalonIds.contains(s.id))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ហាងដែលចូលចិត្ត'),
      body: favSalons.isEmpty
          ? Center(
              child: Text(
                'មិនទាន់មានហាងដែលចូលចិត្តនៅឡើយទេ។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: favSalons.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final salon = favSalons[i];
                return SalonCard(
                  salon: salon,
                  isFavorite: true,
                  onToggleFavorite: () => ref
                      .read(appDataProvider.notifier)
                      .toggleFavorite(salon.id),
                  onTap: () => context.push('/customer/salon/${salon.id}'),
                );
              },
            ),
    );
  }
}
