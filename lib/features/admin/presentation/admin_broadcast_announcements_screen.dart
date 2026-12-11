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
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final announcements = ref.watch(appDataProvider).announcements;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផ្សព្វផ្សាយសេចក្តីជូនដំណឹង'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _msgCtrl,
            label: 'ខ្លឹមសារជូនដំណឹងទៅគ្រប់គ្នា',
            hintText: 'សរសេរសេចក្តីជូនដំណឹង...',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          AppPillButton(
            label: 'ផ្សព្វផ្សាយឥឡូវនេះ',
            onPressed: () {
              if (_msgCtrl.text.trim().isEmpty) return;
              ref
                  .read(appDataProvider.notifier)
                  .broadcastAnnouncement(_msgCtrl.text);
              _msgCtrl.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('បានផ្សព្វផ្សាយសេចក្តីជូនដំណឹងទៅគ្រប់អ្នកប្រើប្រាស់!'),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Text('ប្រវត្តិសេចក្តីជូនដំណឹង', style: AppTypography.titleLarge),
          const SizedBox(height: 10),
          ...announcements.map(
            (a) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(a, style: AppTypography.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
