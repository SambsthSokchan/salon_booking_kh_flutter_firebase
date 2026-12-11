import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerStatusScreen extends ConsumerWidget {
  const OwnerStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salon = ref.watch(ownerSalonProvider);

    final (String title, String body, Color badgeBg, Color badgeFg, IconData icon) =
        switch (salon.status) {
      SalonApprovalStatus.pending => (
          'កំពុងរង់ចាំការអនុម័ត',
          'សំណើចុះឈ្មោះហាង "${salon.nameKm}" កំពុងត្រូវបានពិនិត្យដោយក្រុមការងារ SalonBookingKH។',
          AppColors.warningSoft,
          AppColors.warning,
          Icons.hourglass_top_rounded,
        ),
      SalonApprovalStatus.rejected => (
          'សំណើត្រូវបានបដិសេធ',
          salon.statusReason ??
              'សូមកែសម្រួលព័ត៌មានហាង និងឯកសារបញ្ជាក់ រួចផ្ញើម្តងទៀត។',
          AppColors.errorSoft,
          AppColors.error,
          Icons.error_outline_rounded,
        ),
      SalonApprovalStatus.suspended => (
          'ហាងត្រូវបានផ្អាកបណ្តោះអាសន្ន',
          salon.statusReason ??
              'សូមទាក់ទងក្រុមការងារគាំទ្រដើម្បីពិនិត្យឡើងវិញ។',
          AppColors.errorSoft,
          AppColors.error,
          Icons.pause_circle_outline_rounded,
        ),
      SalonApprovalStatus.approved => (
          'ហាងត្រូវបានអនុម័ត',
          'ហាងរបស់អ្នកដំណើរការជាធម្មតា។',
          AppColors.successSoft,
          AppColors.success,
          Icons.verified_rounded,
        ),
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ស្ថានភាពហាង', showBack: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
              child: Icon(icon, size: 42, color: badgeFg),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppTypography.headlineLarge, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(
              body,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            if (salon.status == SalonApprovalStatus.rejected)
              AppPillButton(
                label: 'កែសម្រួល និងផ្ញើម្តងទៀត',
                onPressed: () => context.push('/owner/register'),
              ),
            if (salon.status == SalonApprovalStatus.approved)
              AppPillButton(
                label: 'ចូលទៅផ្ទាំងគ្រប់គ្រង',
                onPressed: () => context.go('/owner/dashboard'),
              ),
            const SizedBox(height: 12),
            AppPillButton(
              label: 'ត្រឡប់ទៅការចូលគណនី',
              variant: AppPillButtonVariant.outlined,
              onPressed: () {
                ref.read(appDataProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
