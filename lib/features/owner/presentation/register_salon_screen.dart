import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/app_user.dart';
import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class RegisterSalonScreen extends ConsumerStatefulWidget {
  const RegisterSalonScreen({super.key});

  @override
  ConsumerState<RegisterSalonScreen> createState() =>
      _RegisterSalonScreenState();
}

class _RegisterSalonScreenState extends ConsumerState<RegisterSalonScreen> {
  final _nameCtrl = TextEditingController();
  final _customDistrictCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  static const _customOption = 'ផ្សេងៗ (បញ្ចូលខ្លួនឯង)';
  String _district = 'បឹងកេងកង ១';
  bool _isLoading = false;
  Uint8List? _pickedBytes;
  String? _pickedMimeType;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customDistrictCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picked = await pickImageFile();
    if (picked == null || !mounted) return;
    setState(() {
      _pickedBytes = picked.bytes;
      _pickedMimeType = picked.mimeType;
    });
  }

  Future<String> _resolveCoverUrl(String salonId, String fallback) async {
    if (_pickedBytes == null) return fallback;
    final mime = _pickedMimeType ?? 'image/jpeg';
    if (!AppConfig.useMockData) {
      try {
        final storageRef =
            FirebaseStorage.instance.ref('salons/$salonId/cover');
        await storageRef
            .putData(_pickedBytes!, SettableMetadata(contentType: mime))
            .timeout(const Duration(seconds: 8));
        return await storageRef
            .getDownloadURL()
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Fallback to inline data URI if Firebase Storage is unavailable.
      }
    }
    return 'data:$mime;base64,${base64Encode(_pickedBytes!)}';
  }

  @override
  Widget build(BuildContext context) {
    final districtOptions = [
      ...kPhnomPenhDistricts.where((d) => d != 'ទាំងអស់'),
      _customOption,
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ចុះឈ្មោះហាងរបស់អ្នក'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'ដាក់ស្នើព័ត៌មានលម្អិតហាងរបស់អ្នក\nសម្រាប់ការអនុម័តពីអ្នកគ្រប់គ្រង ដើម្បី\nចាប់ផ្តើមទទួលការកក់។',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              side: BorderSide(
                color: _pickedBytes != null
                    ? AppColors.primary
                    : AppColors.primarySoft,
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _pickCoverImage,
              child: _pickedBytes != null
                  ? SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_pickedBytes!, fit: BoxFit.cover),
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
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(() {
                                  _pickedBytes = null;
                                  _pickedMimeType = null;
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      child: Column(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo_camera_outlined,
                              color: AppColors.onPrimarySoft,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'បង្ហោះរូបភាពមុខហាង',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះហាង',
            hintText: 'ឧ. ម៉ាលីស ស្ប៉ា និងប៊ីយូធី',
          ),
          const SizedBox(height: 14),
          Text('ខណ្ឌ / ស្រុក', style: AppTypography.labelMedium),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _district,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceContainer,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusInput),
                borderSide: const BorderSide(color: AppColors.inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusInput),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            items: districtOptions
                .map(
                  (d) => DropdownMenuItem(
                    value: d,
                    child: Text(
                      d == _customOption ? d : '$d, ភ្នំពេញ',
                      style: AppTypography.bodyMedium,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _district = v);
            },
          ),
          if (_district == _customOption) ...[
            const SizedBox(height: 12),
            AppTextField(
              controller: _customDistrictCtrl,
              label: 'ខណ្ឌ / ទីតាំងផ្សេង',
              hintText: 'ឧ. ជ្រោយចង្វារ ឬ ខេត្តសៀមរាប',
              prefixIcon: Icons.location_on_outlined,
            ),
          ],
          const SizedBox(height: 14),
          AppTextField(
            controller: _addressCtrl,
            label: 'អាសយដ្ឋានផ្លូវ',
            hintText: 'ឧ. ផ្លូវ 310, បឹងកេងកង 1',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទហាង',
            keyboardType: TextInputType.phone,
            hintText: '012 998 441',
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Center(
            heightFactor: 1,
            child: AppPillButton(
              label: 'ដាក់ស្នើសុំការអនុម័ត',
              expanded: false,
              isLoading: _isLoading,
              onPressed: _isLoading
                  ? null
                  : () async {
                      final salonName = _nameCtrl.text.trim();
                      if (salonName.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('សូមបញ្ចូលឈ្មោះហាងរបស់អ្នក'),
                          ),
                        );
                        return;
                      }
                      final chosenDistrict = _district == _customOption
                          ? _customDistrictCtrl.text.trim()
                          : _district;
                      if (chosenDistrict.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('សូមបញ្ចូលខណ្ឌ ឬទីតាំងហាងរបស់អ្នក'),
                          ),
                        );
                        return;
                      }
                      setState(() => _isLoading = true);
                      final user = ref.read(authStateProvider);
                      final templateSalon = ref.read(ownerSalonProvider);
                      final salonId =
                          'salon_${DateTime.now().millisecondsSinceEpoch}';
                      final coverUrl = await _resolveCoverUrl(
                        salonId,
                        templateSalon.coverImageUrl,
                      );
                      final newSalon = Salon(
                        id: salonId,
                        ownerId: user?.id ?? 'cust_1',
                        name: salonName,
                        nameKm: salonName,
                        district: chosenDistrict,
                        addressKm: _addressCtrl.text.trim().isEmpty
                            ? '$chosenDistrict, ភ្នំពេញ'
                            : _addressCtrl.text.trim(),
                        phone: _phoneCtrl.text.trim().isEmpty
                            ? (user?.phone.isNotEmpty == true
                                ? user!.phone
                                : '012 345 678')
                            : _phoneCtrl.text.trim(),
                        khqrAccountId: 'salon_kh@aba',
                        descriptionKm:
                            'ហាងកែសម្ផស្ស និងថែរក្សាសម្រស់នៅ$chosenDistrict។',
                        rating: 5.0,
                        reviewCount: 0,
                        priceTier: r'$$',
                        distanceKm: 1.5,
                        isOpenNow: true,
                        coverImageUrl: coverUrl,
                        categories: const ['កាត់សក់', 'ថែរក្សាមុខ'],
                        status: SalonApprovalStatus.pending,
                        workingDays: templateSalon.workingDays,
                      );
                      final error = await ref
                          .read(appDataProvider.notifier)
                          .submitNewSalonApplication(newSalon);
                      if (!context.mounted) return;
                      setState(() => _isLoading = false);
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'បានដាក់ស្នើចុះឈ្មោះហាងរួចរាល់! សូមរង់ចាំ Admin អនុម័ត។',
                          ),
                        ),
                      );
                      if (user?.role == UserRole.owner) {
                        context.go('/owner/status');
                      } else {
                        context.pop();
                      }
                    },
            ),
          ),
        ),
      ),
    );
  }
}
