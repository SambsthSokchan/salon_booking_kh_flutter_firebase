import 'package:flutter/material.dart';

import '../../core/models/app_user.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/app_localizations.dart';

class RoleBottomNavBar extends StatelessWidget {
  const RoleBottomNavBar({
    super.key,
    required this.role,
    required this.currentIndex,
    required this.onTap,
  });

  final UserRole role;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = switch (role) {
      UserRole.customer => [
          (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
          (Icons.explore_outlined, Icons.explore_rounded, l10n.navExplore),
          (
            Icons.calendar_month_outlined,
            Icons.calendar_month_rounded,
            l10n.navBookings,
          ),
          (Icons.person_outline_rounded, Icons.person_rounded, l10n.navProfile),
        ],
      UserRole.owner => [
          (
            Icons.dashboard_outlined,
            Icons.dashboard_rounded,
            l10n.navDashboard,
          ),
          (
            Icons.event_note_outlined,
            Icons.event_note_rounded,
            l10n.navBookings,
          ),
          (Icons.spa_outlined, Icons.spa_rounded, l10n.navServices),
          (Icons.storefront_outlined, Icons.storefront_rounded, l10n.navSettings),
        ],
      UserRole.admin => [
          (
            Icons.verified_user_outlined,
            Icons.verified_user_rounded,
            l10n.navApprovals,
          ),
          (Icons.store_outlined, Icons.store_rounded, l10n.navSalons),
          (Icons.group_outlined, Icons.group_rounded, l10n.navUsers),
          (Icons.bar_chart_outlined, Icons.bar_chart_rounded, l10n.navReports),
        ],
    };

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(AppColors.radiusDefault),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primarySoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              AppColors.radiusPill,
                            ),
                          ),
                          child: Icon(
                            selected ? item.$2 : item.$1,
                            size: 22,
                            color: selected
                                ? AppColors.onPrimarySoft
                                : AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: selected
                                ? AppColors.onPrimarySoft
                                : AppColors.onSurfaceMuted,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
