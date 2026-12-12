import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/staff_member.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/khqr_payment_card.dart';

class PaymentKhqrScreen extends ConsumerWidget {
  const PaymentKhqrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(appDataProvider);
    final draft = ref.watch(bookingDraftProvider);

    final salon = data.salons.where((s) => s.id == draft.salonId).firstOrNull ??
        data.salons.firstOrNull;
    final service =
        data.services.where((s) => s.id == draft.serviceId).firstOrNull ??
            data.services.firstOrNull;
    if (salon == null || service == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'បង់ប្រាក់តាម KHQR'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    StaffMember? staff;
    if (draft.staffId != null) {
      staff = data.staff.where((st) => st.id == draft.staffId).firstOrNull;
    }

    final totalUsd =
        (service.priceUsd - draft.discountUsd).clamp(0.0, 9999.0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បង់ប្រាក់តាម KHQR'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(salon.nameKm, style: AppTypography.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${service.nameKm} • ${draft.timeSlot ?? '10:30'}',
                  style: AppTypography.bodySmall,
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.labelTotal, style: AppTypography.titleMedium),
                    Text(
                      CurrencyFormatter.formatDual(totalUsd),
                      style: AppTypography.mono(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          KhqrPaymentCard(
            merchantName: salon.khqrMerchantName,
            amountUsd: totalUsd,
            qrData:
                'KHQR|${salon.khqrAccountId}|USD|${totalUsd.toStringAsFixed(2)}',
            bookingCode: '#SBK-NEW',
            onOpenBakong: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('កំពុងបើកកម្មវិធី Bakong...')),
              );
            },
            onOpenAba: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('កំពុងបើកកម្មវិធី ABA Mobile...')),
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            'បន្ទាប់ពីបង់ប្រាក់រួច សូមចុចប៊ូតុងខាងក្រោមដើម្បីផ្ញើការបញ្ជាក់ទៅកាន់ហាង។',
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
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
            label: l10n.btnConfirmPayment,
            onPressed: () {
              ref.read(appDataProvider.notifier).createCustomerBooking(
                    salon: salon,
                    service: service,
                    staff: staff,
                    date: draft.date ?? DateTime.now(),
                    timeSlot: draft.timeSlot ?? '10:30',
                    voucherCode: draft.voucherCode,
                    discountUsd: draft.discountUsd,
                    notes: draft.notes,
                    paymentMethod: PaymentMethod.khqr,
                    paymentStatus: PaymentStatus.pendingVerification,
                  );
              context.go('/customer/booking-confirmed');
            },
          ),
        ),
      ),
    );
  }
}
