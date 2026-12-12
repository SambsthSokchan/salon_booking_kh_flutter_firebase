import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class SubmitRequestScreen extends ConsumerStatefulWidget {
  const SubmitRequestScreen({super.key});

  @override
  ConsumerState<SubmitRequestScreen> createState() => _SubmitRequestScreenState();
}

class _SubmitRequestScreenState extends ConsumerState<SubmitRequestScreen> {
  final _bookingCodeCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _category = 'បញ្ហាការកក់';
  bool _hasAttachment = false;

  static const _categories = [
    'បញ្ហាការកក់',
    'ការទូទាត់ / KHQR',
    'គណនី',
    'ក្លាយជាដៃគូ',
    'ផ្សេងៗ',
  ];

  @override
  void dispose() {
    _bookingCodeCtrl.dispose();
    _subjectCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផ្ញើសំណើជំនួយ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text('តើយើងអាចជួយអ្វីអ្នកបាន?', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _categories.map((c) {
              final selected = _category == c;
              return Material(
                color: selected ? AppColors.primary : AppColors.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.outline,
                  ),
                ),
                child: InkWell(
                  onTap: () => setState(() => _category = c),
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Text(
                      c,
                      style: AppTypography.labelMedium.copyWith(
                        color:
                            selected ? AppColors.onPrimary : AppColors.onSurface,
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
          AppTextField(
            controller: _bookingCodeCtrl,
            label: 'លេខកូដកក់ (ស្រេចចិត្ត)',
            hintText: 'ឧ. SB-1204-0142',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _subjectCtrl,
            label: 'ប្រធានបទ',
            hintText: 'ឧ. ស្នើសុំបង្វិលប្រាក់សម្រាប់ការណាត់ជួបដែលបានបោះបង់',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _msgCtrl,
            label: 'ព័ត៌មានលម្អិត',
            hintText: 'រៀបរាប់អំពីសំណើរបស់អ្នក ដើម្បីឱ្យ\nក្រុមការងារយើងអាចជួយបាន...',
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              side: BorderSide(
                color: _hasAttachment ? AppColors.primary : AppColors.primarySoft,
                width: 1.3,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                setState(() => _hasAttachment = !_hasAttachment);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _hasAttachment
                          ? 'បានភ្ជាប់រូបថតអេក្រង់គំរូ!'
                          : 'បានដកឯកសារភ្ជាប់ចេញ',
                    ),
                  ),
                );
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.attach_file_rounded,
                        size: 18,
                        color: AppColors.onPrimarySoft,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _hasAttachment
                            ? 'បានភ្ជាប់រូបថតអេក្រង់ (screenshot.png)'
                            : 'ភ្ជាប់រូបថតអេក្រង់ ឬវិក្កយបត្រ (ស្រេចចិត្ត)',
                        style: AppTypography.bodySmall.copyWith(
                          color: _hasAttachment
                              ? AppColors.accentText
                              : AppColors.onSurfaceMuted,
                          fontWeight: _hasAttachment
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
          child: AppPillButton(
            label: 'ផ្ញើសំណើ',
            onPressed: () {
              final bookingCode = _bookingCodeCtrl.text.trim();
              final details = _msgCtrl.text.trim();
              final fullMessage = bookingCode.isEmpty
                  ? details
                  : '[$bookingCode] $details';
              ref.read(appDataProvider.notifier).submitSupportTicket(
                    subjectKm: _subjectCtrl.text.trim().isEmpty
                        ? _category
                        : _subjectCtrl.text.trim(),
                    categoryKm: _category,
                    messageKm: fullMessage,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានផ្ញើសំណើជំនួយដោយជោគជ័យ!'),
                ),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
