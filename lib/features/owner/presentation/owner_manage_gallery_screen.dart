import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerManageGalleryScreen extends ConsumerWidget {
  const OwnerManageGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'គ្រប់គ្រងរូបភាពស្នាដៃ'),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: salon.galleryUrls.length,
        itemBuilder: (context, i) {
          final url = salon.galleryUrls[i];
          return Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.primarySoft,
                    child: const Icon(Icons.image_outlined),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    color: Colors.white,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => ref
                        .read(appDataProvider.notifier)
                        .removeGalleryPhoto(salon.id, url),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: AppPillButton(
            label: 'បន្ថែមរូបភាពថ្មី',
            icon: Icons.add_photo_alternate_outlined,
            onPressed: () {
              ref.read(appDataProvider.notifier).addGalleryPhoto(
                    salon.id,
                    'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=800',
                  );
            },
          ),
        ),
      ),
    );
  }
}
