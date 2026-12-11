import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../l10n/app_localizations.dart';
import 'app_pill_button.dart';

class KhqrPaymentCard extends StatelessWidget {
  const KhqrPaymentCard({
    super.key,
    required this.merchantName,
    required this.amountUsd,
    required this.qrData,
    this.bookingCode,
    this.onOpenBakong,
    this.onOpenAba,
  });

  final String merchantName;
  final double amountUsd;
  final String qrData;
  final String? bookingCode;
  final VoidCallback? onOpenBakong;
  final VoidCallback? onOpenAba;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            color: const Color(0xFFE1232E),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'KHQR',
                  style: AppTypography.mono(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (bookingCode != null)
                  Text(
                    bookingCode!,
                    style: AppTypography.mono(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  merchantName,
                  style: AppTypography.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatUsd(amountUsd),
                  style: AppTypography.mono(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.formatKhr(amountUsd),
                  style: AppTypography.mono(
                    fontSize: 15,
                    color: AppColors.accentText,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 190,
                    backgroundColor: Colors.white,
                  ),
                ),
                if (onOpenBakong != null || onOpenAba != null) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (onOpenBakong != null)
                        Expanded(
                          child: AppPillButton(
                            label: l10n.btnOpenBakong,
                            variant: AppPillButtonVariant.soft,
                            onPressed: onOpenBakong,
                          ),
                        ),
                      if (onOpenBakong != null && onOpenAba != null)
                        const SizedBox(width: 10),
                      if (onOpenAba != null)
                        Expanded(
                          child: AppPillButton(
                            label: l10n.btnOpenAba,
                            variant: AppPillButtonVariant.outlined,
                            onPressed: onOpenAba,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
