import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_top_bar.dart';

class SalonPortfolioGalleryScreen extends ConsumerWidget {
  const SalonPortfolioGalleryScreen({super.key, required this.salonId});

  final String salonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salons = ref.watch(appDataProvider).salons;
    final salon = salons.where((s) => s.id == salonId).firstOrNull ??
        salons.firstOrNull;
    if (salon == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'រូបភាពស្នាដៃ'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final images = salon.galleryUrls.isEmpty
        ? [salon.coverImageUrl]
        : salon.galleryUrls;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(title: 'រូបភាពស្នាដៃ • ${salon.nameKm}'),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: images.length,
        itemBuilder: (context, i) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppColors.radiusCard),
            child: Image.network(
              images[i],
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.primarySoft,
                child: const Icon(Icons.image_outlined, size: 40),
              ),
            ),
          );
        },
      ),
    );
  }
}
