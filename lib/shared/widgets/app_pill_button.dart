import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum AppPillButtonVariant { primary, soft, outlined, danger }

class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppPillButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppPillButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final BorderSide? border;

    switch (variant) {
      case AppPillButtonVariant.primary:
        bg = AppColors.primary;
        fg = AppColors.onPrimary;
        border = null;
      case AppPillButtonVariant.soft:
        bg = AppColors.primarySoft;
        fg = AppColors.onPrimarySoft;
        border = null;
      case AppPillButtonVariant.outlined:
        bg = AppColors.surfaceContainer;
        fg = AppColors.onSurface;
        border = const BorderSide(color: AppColors.outline, width: 1.2);
      case AppPillButtonVariant.danger:
        bg = AppColors.errorSoft;
        fg = AppColors.error;
        border = const BorderSide(color: AppColors.error, width: 1);
    }

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLarge.copyWith(color: fg),
                ),
              ),
            ],
          );

    final button = Material(
      color: onPressed == null ? bg.withValues(alpha: 0.55) : bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: border ?? BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        onTap: isLoading ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          child: Center(
            widthFactor: expanded ? null : 1,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
