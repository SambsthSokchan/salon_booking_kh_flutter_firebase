import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerPayoutKhqrScreen extends ConsumerStatefulWidget {
  const OwnerPayoutKhqrScreen({super.key});

  @override
  ConsumerState<OwnerPayoutKhqrScreen> createState() =>
      _OwnerPayoutKhqrScreenState();
}

class _OwnerPayoutKhqrScreenState extends ConsumerState<OwnerPayoutKhqrScreen> {
  static const _banks = [
    'ធនាគារ ABA',
    'អេស៊ីលីដា',
    'វីង (Wing)',
    'កាណាឌីយ៉ា',
  ];

  late TextEditingController _holderCtrl;
  late TextEditingController _accountCtrl;
  String _selectedBank = 'ធនាគារ ABA';
  Uint8List? _qrBytes;

  @override
  void initState() {
    super.initState();
    final salon = ref.read(ownerSalonProvider);
    _holderCtrl = TextEditingController(
      text: salon.nameKm.isNotEmpty ? salon.nameKm.toUpperCase() : '',
    );
    _accountCtrl = TextEditingController(text: salon.khqrAccountId);
  }

  @override
  void dispose() {
    _holderCtrl.dispose();
    _accountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickQrImage() async {
    final picked = await pickImageFile();
    if (picked == null || !mounted) return;
    setState(() => _qrBytes = picked.bytes);
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'ការដកប្រាក់ និង KHQR',
        actions: [
          TextButton(
            onPressed: () => context.push('/owner/payout-history'),
            child: Text(
              'ប្រវត្តិ',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentText,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('ជ្រើសរើសធនាគារ', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _banks.map((bank) {
              final selected = _selectedBank == bank;
              return Material(
                color: selected
                    ? AppColors.primarySoft
                    : AppColors.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.outline,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  onTap: () => setState(() => _selectedBank = bank),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      bank,
                      style: AppTypography.labelSmall.copyWith(
                        color: selected
                            ? AppColors.onPrimarySoft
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
          AppTextField(
            controller: _holderCtrl,
            label: 'ឈ្មោះម្ចាស់គណនី',
            hintText: 'KANIKA BEAUTY',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _accountCtrl,
            label: 'លេខគណនី (USD)',
            hintText: '001 234 567',
          ),
          const SizedBox(height: 16),
          Text('កូដ KHQR របស់ហាង', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Material(
            color: AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              side: BorderSide(
                color: _qrBytes != null
                    ? AppColors.primary
                    : AppColors.primarySoft,
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _pickQrImage,
              child: _qrBytes != null
                  ? SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_qrBytes!, fit: BoxFit.contain),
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
                                onPressed: () =>
                                    setState(() => _qrBytes = null),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 28,
                      ),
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
                              Icons.qr_code_2_rounded,
                              color: AppColors.onPrimarySoft,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'បង្ហោះរូបភាព KHQR',
                            style: AppTypography.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'អតិថិជននឹងស្កែនកូដ QR នេះដើម្បីទូទាត់',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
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
              label: 'រក្សាទុកព័ត៌មានទូទាត់',
              expanded: false,
              onPressed: () {
                final acct = _accountCtrl.text.trim();
                if (acct.isNotEmpty) {
                  ref.read(appDataProvider.notifier).updateSalonProfile(
                        salon.copyWith(khqrAccountId: acct),
                      );
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('បានរក្សាទុកព័ត៌មានទូទាត់ KHQR!'),
                  ),
                );
                context.pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}
