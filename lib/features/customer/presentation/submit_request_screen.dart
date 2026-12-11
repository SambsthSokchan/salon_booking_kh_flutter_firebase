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
  final _subjectCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _category = 'ការបង់ប្រាក់ KHQR';

  static const _categories = [
    'ការបង់ប្រាក់ KHQR',
    'ការកក់ និងម៉ោងណាត់',
    'គណនីអ្នកប្រើប្រាស់',
    'ផ្សេងៗ',
  ];

  @override
  void dispose() {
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
        padding: const EdgeInsets.all(20),
        children: [
          Text('ប្រភេទបញ្ហា', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) {
              return ChoiceChip(
                label: Text(c),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _subjectCtrl,
            label: 'ប្រធានបទ',
            hintText: 'ឧ. មិនទាន់ទទួលការបញ្ជាក់ KHQR',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _msgCtrl,
            label: 'បរិយាយលម្អិត',
            hintText: 'សូមសរសេរព័ត៌មានលម្អិតអំពីបញ្ហារបស់អ្នក...',
            maxLines: 4,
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
            label: 'ផ្ញើសំណើជំនួយ',
            onPressed: () {
              ref.read(appDataProvider.notifier).submitSupportTicket(
                    subjectKm: _subjectCtrl.text.trim().isEmpty
                        ? _category
                        : _subjectCtrl.text.trim(),
                    categoryKm: _category,
                    messageKm: _msgCtrl.text.trim(),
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
