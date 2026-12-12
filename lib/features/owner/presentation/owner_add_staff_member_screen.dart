import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/staff_member.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerAddStaffMemberScreen extends ConsumerStatefulWidget {
  const OwnerAddStaffMemberScreen({super.key});

  @override
  ConsumerState<OwnerAddStaffMemberScreen> createState() =>
      _OwnerAddStaffMemberScreenState();
}

class _OwnerAddStaffMemberScreenState
    extends ConsumerState<OwnerAddStaffMemberScreen> {
  final _nameCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  static const _serviceChips = [
    'កាត់សក់',
    'ថែរក្សាស្បែកមុខ',
    'ធ្វើក្រចកដៃ',
    'ស្ប៉ា',
    'ផាត់មុខ',
  ];

  final Set<String> _selectedServices = {'កាត់សក់', 'ថែរក្សាស្បែកមុខ'};
  bool _isAvailable = true;
  bool _isSaving = false;
  Uint8List? _pickedBytes;
  String? _pickedMimeType;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await pickImageFile();
    if (picked == null || !mounted) return;
    setState(() {
      _pickedBytes = picked.bytes;
      _pickedMimeType = picked.mimeType;
    });
  }

  Future<String?> _resolveAvatarUrl(String salonId, String staffId) async {
    if (_pickedBytes == null) return null;
    final mime = _pickedMimeType ?? 'image/jpeg';
    if (!AppConfig.useMockData) {
      try {
        final storageRef = FirebaseStorage.instance
            .ref('salons/$salonId/staff/$staffId');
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
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បន្ថែមបុគ្គលិក'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _pickedBytes != null
                        ? Image.memory(_pickedBytes!, fit: BoxFit.cover)
                        : const Icon(
                            Icons.photo_camera_outlined,
                            color: AppColors.onPrimarySoft,
                            size: 28,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Text(
                    _pickedBytes != null ? 'ប្តូររូបភាព' : 'បង្ហោះរូបភាព',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះពេញ',
            hintText: 'ឧ. សុភា ចាន់',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _roleCtrl,
            label: 'តួនាទី / ជំនាញ',
            hintText: 'ឧ. ជាងសក់ជាន់ខ្ពស់',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទ',
            keyboardType: TextInputType.phone,
            hintText: '012 345 678',
          ),
          const SizedBox(height: 16),
          Text('សេវាកម្មដែលទទួលបន្ទុក', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _serviceChips.map((chip) {
              final selected = _selectedServices.contains(chip);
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
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedServices.remove(chip);
                      } else {
                        _selectedServices.add(chip);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      chip,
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
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'អាចទទួលការកក់បាន',
                    style: AppTypography.titleMedium,
                  ),
                ),
                Switch(
                  value: _isAvailable,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _isAvailable = v),
                ),
              ],
            ),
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
              label: _isSaving ? 'កំពុងរក្សាទុក...' : 'រក្សាទុកបុគ្គលិក',
              expanded: false,
              onPressed: _isSaving
                  ? null
                  : () async {
                      if (_nameCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('សូមបញ្ចូលឈ្មោះបុគ្គលិក'),
                          ),
                        );
                        return;
                      }
                      setState(() => _isSaving = true);
                      final staffId =
                          'stf_${DateTime.now().millisecondsSinceEpoch}';
                      final avatarUrl =
                          await _resolveAvatarUrl(salon.id, staffId);
                      try {
                        await ref.read(appDataProvider.notifier).addStaffMember(
                              StaffMember(
                                id: staffId,
                                salonId: salon.id,
                                name: _nameCtrl.text.trim(),
                                roleKm: _roleCtrl.text.trim().isEmpty
                                    ? 'ជាងសក់ជាន់ខ្ពស់'
                                    : _roleCtrl.text.trim(),
                                phone: _phoneCtrl.text.trim(),
                                isAvailable: _isAvailable,
                                avatarUrl: avatarUrl,
                              ),
                            );
                        if (context.mounted) context.pop();
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSaving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('មិនអាចរក្សាទុកបុគ្គលិកបានទេ: $e'),
                            ),
                          );
                        }
                      }
                    },
            ),
          ),
        ),
      ),
    );
  }
}
