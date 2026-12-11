import 'package:flutter/material.dart';

import '../../core/models/booking.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/app_localizations.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (String label, Color bg, Color fg) = switch (status) {
      BookingStatus.pending => (
          l10n.statusPending,
          AppColors.warningSoft,
          AppColors.warning,
        ),
      BookingStatus.confirmed => (
          l10n.statusConfirmed,
          AppColors.primarySoft,
          AppColors.onPrimarySoft,
        ),
      BookingStatus.completed => (
          l10n.statusCompleted,
          AppColors.successSoft,
          AppColors.success,
        ),
      BookingStatus.cancelled => (
          l10n.statusCancelled,
          AppColors.errorSoft,
          AppColors.error,
        ),
      BookingStatus.noShow => (
          l10n.statusNoShow,
          AppColors.surfaceContainerLow,
          AppColors.onSurfaceMuted,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
