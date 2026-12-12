import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  int _tabIndex = 0; // 0: upcoming, 1: completed, 2: cancelled

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookings = ref.watch(appDataProvider).bookings.where((b) {
      if (b.isWalkIn) return false;
      return switch (_tabIndex) {
        0 => b.status == BookingStatus.pending ||
            b.status == BookingStatus.confirmed,
        1 => b.status == BookingStatus.completed,
        _ => b.status == BookingStatus.cancelled ||
            b.status == BookingStatus.noShow,
      };
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text('ការកក់របស់ខ្ញុំ', style: AppTypography.headlineLarge),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outline),
                ),
              ),
              child: Row(
                children: [
                  _BookingTabItem(
                    label: 'ជិតមកដល់',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  const SizedBox(width: 24),
                  _BookingTabItem(
                    label: 'បានបញ្ចប់',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  const SizedBox(width: 24),
                  _BookingTabItem(
                    label: 'បានបោះបង់',
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: bookings.isEmpty
                  ? _EmptyBookingsState(
                      label: _tabIndex == 0
                          ? 'មិនទាន់មាន ការកក់ជិតមកដល់ទេ'
                          : l10n.labelNoBookingsYet,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final b = bookings[i];
                        return InkWell(
                          onTap: () =>
                              context.push('/customer/bookings/${b.id}'),
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusCard),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(AppColors.radiusCard),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      b.code,
                                      style: AppTypography.mono(
                                        color: AppColors.accentText,
                                      ),
                                    ),
                                    BookingStatusBadge(status: b.status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  b.salonNameKm,
                                  style: AppTypography.titleMedium,
                                ),
                                Text(
                                  b.serviceNameKm,
                                  style: AppTypography.bodySmall,
                                ),
                                const Divider(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${b.appointmentDate.day}/${b.appointmentDate.month} • ${b.timeSlot}',
                                      style: AppTypography.labelMedium,
                                    ),
                                    Text(
                                      CurrencyFormatter.formatDual(b.totalUsd),
                                      style: AppTypography.mono(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBookingsState extends StatelessWidget {
  const _EmptyBookingsState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                size: 38,
                color: AppColors.onPrimarySoft,
              ),
            ),
            const SizedBox(height: 16),
            Text(label, style: AppTypography.titleLarge),
            const SizedBox(height: 6),
            Text(
              'អ្នកមិនទាន់បានកក់ការណាត់ជួបហាងណាមួយនៅឡើយទេ។ ស្វែងរកហាងកំពូលៗនៅភ្នំពេញ។',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AppPillButton(
              label: 'ស្វែងរកហាង',
              expanded: false,
              onPressed: () => context.go('/customer/explore'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingTabItem extends StatelessWidget {
  const _BookingTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.onSurface : Colors.transparent,
              width: 2.2,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelLarge.copyWith(
            color: selected ? AppColors.onSurface : AppColors.onSurfaceMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
