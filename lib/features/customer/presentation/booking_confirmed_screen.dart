import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';

class BookingConfirmedScreen extends ConsumerWidget {
  const BookingConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final booking =
        data.bookings.where((b) => b.id == data.lastConfirmedBookingId).firstOrNull ??
            data.bookings.firstOrNull;
    if (booking == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'ការកក់ត្រូវបានផ្ញើដោយជោគជ័យ!',
                style: AppTypography.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'ហាងកំពុងផ្ទៀងផ្ទាត់ការបង់ប្រាក់ KHQR របស់អ្នក។',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  children: [
                    Text(
                      booking.code,
                      style: AppTypography.mono(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentText,
                      ),
                    ),
                    const Divider(height: 22),
                    _InfoRow('ហាង', booking.salonNameKm),
                    const SizedBox(height: 8),
                    _InfoRow('សេវាកម្ម', booking.serviceNameKm),
                    const SizedBox(height: 8),
                    _InfoRow('ម៉ោងណាត់', booking.timeSlot),
                    const SizedBox(height: 8),
                    _InfoRow(
                      'សរុប',
                      CurrencyFormatter.formatDual(booking.totalUsd),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppPillButton(
                label: 'មើលការកក់របស់ខ្ញុំ',
                onPressed: () => context.go('/customer/bookings'),
              ),
              const SizedBox(height: 10),
              AppPillButton(
                label: 'ត្រឡប់ទៅទំព័រដើម',
                variant: AppPillButtonVariant.outlined,
                onPressed: () => context.go('/customer/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall),
        Flexible(
          child: Text(
            value,
            style: AppTypography.labelLarge,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
