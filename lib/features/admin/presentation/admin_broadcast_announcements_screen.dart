import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AdminBroadcastAnnouncementsScreen extends ConsumerStatefulWidget {
  const AdminBroadcastAnnouncementsScreen({super.key});

  @override
  ConsumerState<AdminBroadcastAnnouncementsScreen> createState() =>
      _AdminBroadcastAnnouncementsScreenState();
}

class _AdminBroadcastAnnouncementsScreenState
    extends ConsumerState<AdminBroadcastAnnouncementsScreen> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String _audience = 'អ្នកប្រើទាំងអស់';

  static const _audiences = [
    'អ្នកប្រើទាំងអស់',
    'តែអតិថិជន',
    'ម្ចាស់ហាង',
    'ភ្នំពេញ (បឹងកេងកង១)',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final announcements = ref.watch(appDataProvider).announcements;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផ្ញើសេចក្តីជូនដំណឹង'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text('ផ្ញើទៅកាន់', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _audiences.map((a) {
              final selected = _audience == a;
              return Material(
                color: selected ? AppColors.primarySoft : AppColors.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  side: BorderSide(
                    color: selected ? AppColors.primarySoft : AppColors.outline,
                  ),
                ),
                child: InkWell(
                  onTap: () => setState(() => _audience = a),
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      a,
                      style: AppTypography.labelMedium.copyWith(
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
          const SizedBox(height: 18),
          AppTextField(
            controller: _titleCtrl,
            label: 'ចំណងជើង',
            hintText: 'ប្រូម៉ូសិនពិសេសចុងសប្តាហ៍!',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _msgCtrl,
            label: 'ខ្លឹមសារសារ',
            hintText: 'សរសេរខ្លឹមសារជូនដំណឹង...',
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          Text('បានផ្ញើថ្មីៗ', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          ...announcements.map(
            (a) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a, style: AppTypography.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'បានផ្ញើទៅ$_audience · ថ្ងៃនេះ',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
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
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: AppPillButton(
              label: 'ផ្ញើការជូនដំណឹង',
              expanded: false,
              onPressed: () {
                final title = _titleCtrl.text.trim();
                final body = _msgCtrl.text.trim();
                if (title.isEmpty && body.isEmpty) return;
                final text = title.isNotEmpty ? title : body;
                ref
                    .read(appDataProvider.notifier)
                    .broadcastAnnouncement(text);
                _titleCtrl.clear();
                _msgCtrl.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('បានផ្ញើសេចក្តីជូនដំណឹងទៅ $_audience!'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
