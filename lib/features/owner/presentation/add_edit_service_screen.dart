import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/salon_service.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../shared/widgets/app_image.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AddEditServiceScreen extends ConsumerStatefulWidget {
  const AddEditServiceScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  ConsumerState<AddEditServiceScreen> createState() =>
      _AddEditServiceScreenState();
}

class _AddEditServiceScreenState extends ConsumerState<AddEditServiceScreen> {
  late TextEditingController _nameKmCtrl;
  late TextEditingController _priceCtrl;
  String _category = 'កាត់សក់';
  int _durationMinutes = 60;
  final Set<String> _selectedStaffIds = {};
  Uint8List? _pickedBytes;
  String? _pickedMimeType;
  String _existingImageUrl = '';
  bool _isSaving = false;
  SalonService? _existing;

  static const _durationOptions = [30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    final services = ref.read(appDataProvider).services;
    if (widget.serviceId != null) {
      _existing =
          services.where((s) => s.id == widget.serviceId).firstOrNull;
    }
    _nameKmCtrl = TextEditingController(text: _existing?.nameKm ?? '');
    _priceCtrl = TextEditingController(
      text: _existing != null ? _existing!.priceUsd.toStringAsFixed(0) : '20',
    );
    _durationMinutes = _existing?.durationMinutes ?? 60;
    _existingImageUrl = _existing?.imageUrl ?? '';
    if (_existing != null) _category = _existing!.categoryKm;
  }

  Future<void> _pickImage() async {
    final picked = await pickImageFile();
    if (picked == null || !mounted) return;
    setState(() {
      _pickedBytes = picked.bytes;
      _pickedMimeType = picked.mimeType;
    });
  }

  Future<String> _resolveImageUrl(String salonId, String serviceId) async {
    if (_pickedBytes == null) return _existingImageUrl;
    final mime = _pickedMimeType ?? 'image/jpeg';
    if (!AppConfig.useMockData) {
      try {
        final storageRef = FirebaseStorage.instance
            .ref('salons/$salonId/services/$serviceId');
        await storageRef
            .putData(_pickedBytes!, SettableMetadata(contentType: mime))
            .timeout(const Duration(seconds: 8));
        return await storageRef
            .getDownloadURL()
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Fallback to inline data URI if Firebase Storage is unavailable/blocked.
      }
    }
    return 'data:$mime;base64,${base64Encode(_pickedBytes!)}';
  }

  @override
  void dispose() {
    _nameKmCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();
    final priceUsd = double.tryParse(_priceCtrl.text.trim()) ?? 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: _existing == null ? 'បន្ថែមសេវាកម្មថ្មី' : 'កែប្រែសេវាកម្ម',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _buildImagePickerCard(),
          const SizedBox(height: 18),
          AppTextField(
            controller: _nameKmCtrl,
            label: 'ឈ្មោះសេវាកម្ម',
            hintText: 'ឧ. ថែរក្សាស្បែកមុខពិសេស',
          ),
          const SizedBox(height: 18),
          Text('ប្រភេទ', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                kServiceCategories.where((c) => c != 'ទាំងអស់').map((cat) {
              return _ServicePillChip(
                label: cat,
                selected: _category == cat,
                onTap: () => setState(() => _category = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('តម្លៃ (USD)', style: AppTypography.labelMedium),
          const SizedBox(height: 6),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixText: '\$ ',
              suffixText: '≈ ${CurrencyFormatter.formatKhr(priceUsd)}',
              suffixStyle: AppTypography.labelSmall.copyWith(
                color: AppColors.accentText,
                fontWeight: FontWeight.w600,
              ),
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
          ),
          const SizedBox(height: 18),
          Text('រយៈពេល', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._durationOptions.map((mins) {
                return _ServicePillChip(
                  label: '$mins នាទី',
                  selected: _durationMinutes == mins,
                  onTap: () => setState(() => _durationMinutes = mins),
                );
              }),
              _ServicePillChip(
                label: _durationOptions.contains(_durationMinutes)
                    ? 'កំណត់ពេលវេលា'
                    : 'កំណត់៖ $_durationMinutes នាទី',
                selected: !_durationOptions.contains(_durationMinutes),
                onTap: _pickCustomDuration,
              ),
            ],
          ),
          if (staff.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('បុគ្គលិកទទួលបន្ទុក', style: AppTypography.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: staff.map((st) {
                final selected = _selectedStaffIds.contains(st.id);
                return _ServicePillChip(
                  label: st.name,
                  selected: selected,
                  onTap: () {
                    setState(() {
                      if (!selected) {
                        _selectedStaffIds.add(st.id);
                      } else {
                        _selectedStaffIds.remove(st.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainer,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: AppPillButton(
              label: _isSaving ? 'កំពុងរក្សាទុក...' : 'រក្សាទុកសេវាកម្ម',
              expanded: false,
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      final serviceId = _existing?.id ??
                          'srv_${DateTime.now().millisecondsSinceEpoch}';
                      final imageUrl =
                          await _resolveImageUrl(salon.id, serviceId);
                      final service = SalonService(
                        id: serviceId,
                        salonId: salon.id,
                        nameKm: _nameKmCtrl.text.trim().isEmpty
                            ? 'សេវាកម្មថ្មី'
                            : _nameKmCtrl.text.trim(),
                        nameEn: _existing?.nameEn ?? 'Salon Service',
                        categoryKm: _category,
                        priceUsd: double.tryParse(_priceCtrl.text.trim()) ?? 20,
                        durationMinutes: _durationMinutes,
                        imageUrl: imageUrl,
                      );
                      try {
                        await ref
                            .read(appDataProvider.notifier)
                            .upsertService(service);
                        if (mounted) {
                          context.pop();
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSaving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('មិនអាចរក្សាទុកសេវាកម្មបានទេ: $e'),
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

  Future<void> _pickCustomDuration() async {
    final ctrl = TextEditingController(text: _durationMinutes.toString());
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final current = int.tryParse(ctrl.text.trim()) ?? _durationMinutes;
          return AlertDialog(
            title: const Text('កំណត់រយៈពេលសេវាកម្ម'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'រយៈពេល (នាទី)',
                    suffixText: 'នាទី',
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: current > 5
                          ? () => setDialogState(() {
                                ctrl.text = (current - 5).toString();
                              })
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$current នាទី', style: AppTypography.titleMedium),
                    IconButton(
                      onPressed: () => setDialogState(() {
                        ctrl.text = (current + 5).toString();
                      }),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('បោះបង់'),
              ),
              FilledButton(
                onPressed: () {
                  final mins = int.tryParse(ctrl.text.trim());
                  if (mins != null && mins > 0) {
                    Navigator.pop(ctx, mins);
                  }
                },
                child: const Text('យល់ព្រម'),
              ),
            ],
          );
        },
      ),
    );
    ctrl.dispose();
    if (picked != null && mounted) {
      setState(() => _durationMinutes = picked);
    }
  }

  Widget _buildImagePickerCard() {
    final hasImage = _pickedBytes != null || _existingImageUrl.isNotEmpty;
    return Material(
      color: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusCard),
        side: BorderSide(
          color: hasImage ? AppColors.primary : AppColors.primarySoft,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _pickImage,
        child: hasImage
            ? SizedBox(
                height: 170,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_pickedBytes != null)
                      Image.memory(_pickedBytes!, fit: BoxFit.cover)
                    else
                      AppImage(src: _existingImageUrl, fit: BoxFit.cover),
                    Positioned(
                      top: 10,
                      right: 10,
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
                            _existingImageUrl = '';
                          }),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusPill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_camera_outlined,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ប្តូររូបភាព',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 26),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        color: AppColors.onPrimarySoft,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'បង្ហោះរូបភាពសេវាកម្ម',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ServicePillChip extends StatelessWidget {
  const _ServicePillChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
