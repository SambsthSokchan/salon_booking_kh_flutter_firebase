import 'dart:convert';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../shared/widgets/app_image.dart';

class OwnerManageGalleryScreen extends ConsumerStatefulWidget {
  const OwnerManageGalleryScreen({super.key});

  @override
  ConsumerState<OwnerManageGalleryScreen> createState() =>
      _OwnerManageGalleryScreenState();
}

class _OwnerManageGalleryScreenState
    extends ConsumerState<OwnerManageGalleryScreen> {
  String _selectedCat = 'ទាំងអស់';
  bool _isUploading = false;

  static const _categories = [
    'ទាំងអស់',
    'សក់',
    'មុខ',
    'ក្រចក',
    'ទិដ្ឋភាពហាង',
  ];

  static const _defaultTags = [
    'ថែរក្សាស្បែកមុខ',
    'កាត់សក់',
    'លាបជែលក្រចក',
    'លាបពណ៌សក់',
    'ទិដ្ឋភាពហាង',
  ];

  String _tagForUrl(String url, int index) {
    final uri = Uri.tryParse(url);
    final tag = uri?.queryParameters['tag'];
    if (tag != null && tag.isNotEmpty) return tag;
    return _defaultTags[index % _defaultTags.length];
  }

  Future<void> _uploadPhoto(String salonId) async {
    final picked = await pickImageFile();
    if (picked == null || !mounted) return;
    setState(() => _isUploading = true);
    try {
      String url;
      if (!AppConfig.useMockData) {
        try {
          final fileId = 'gal_${DateTime.now().millisecondsSinceEpoch}';
          final storageRef = FirebaseStorage.instance
              .ref('salons/$salonId/gallery/$fileId');
          await storageRef
              .putData(
                picked.bytes,
                SettableMetadata(contentType: picked.mimeType),
              )
              .timeout(const Duration(seconds: 8));
          url = await storageRef
              .getDownloadURL()
              .timeout(const Duration(seconds: 5));
        } catch (_) {
          url = 'data:${picked.mimeType};base64,${base64Encode(picked.bytes)}';
        }
      } else {
        url = 'data:${picked.mimeType};base64,${base64Encode(picked.bytes)}';
      }
      await ref.read(appDataProvider.notifier).addGalleryPhoto(salonId, url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('មិនអាចបង្ហោះរូបភាពបានទេ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final indexed = [
      for (var i = 0; i < salon.galleryUrls.length; i++)
        (url: salon.galleryUrls[i], tag: _tagForUrl(salon.galleryUrls[i], i)),
    ];
    final filtered = _selectedCat == 'ទាំងអស់'
        ? indexed
        : indexed.where((item) => item.tag.contains(_selectedCat)).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'វិចិត្រសាលហាង',
                    style: AppTypography.headlineLarge,
                  ),
                ),
                Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: _isUploading ? null : () => _uploadPhoto(salon.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        _isUploading ? 'កំពុងបង្ហោះ...' : '+ បង្ហោះ',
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
            const SizedBox(height: 8),
            Text(
              'បង្ហាញស្នាដៃល្អបំផុតរបស់អ្នក ដើម្បី\nទាក់ទាញអតិថិជនបន្ថែម (${salon.galleryUrls.length}/20 រូបភាព)',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final selected = _selectedCat == cat;
                return Material(
                  color:
                      selected ? AppColors.primary : AppColors.surfaceContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.outline,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: () => setState(() => _selectedCat = cat),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        cat,
                        style: AppTypography.labelSmall.copyWith(
                          color: selected
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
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
                        Icons.photo_library_outlined,
                        color: AppColors.onPrimarySoft,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'មិនទាន់មានរូបភាពនៅឡើយទេ',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ចុច + បង្ហោះ ដើម្បីបន្ថែមរូបភាពស្នាដៃរបស់ហាងអ្នក។',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final item = filtered[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImage(src: item.url, fit: BoxFit.cover),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: AppColors.surfaceContainer,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => ref
                                  .read(appDataProvider.notifier)
                                  .removeGalleryPhoto(salon.id, item.url),
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(AppColors.radiusPill),
                            ),
                            child: Text(
                              item.tag,
                              style: AppTypography.labelSmall.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
