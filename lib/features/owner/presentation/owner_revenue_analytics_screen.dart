import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerRevenueAnalyticsScreen extends ConsumerStatefulWidget {
  const OwnerRevenueAnalyticsScreen({super.key});

  @override
  ConsumerState<OwnerRevenueAnalyticsScreen> createState() =>
      _OwnerRevenueAnalyticsScreenState();
}

class _OwnerRevenueAnalyticsScreenState
    extends ConsumerState<OwnerRevenueAnalyticsScreen> {
  String _period = 'សប្តាហ៍នេះ';

  static const _periods = ['សប្តាហ៍នេះ', 'ខែនេះ', 'ឆ្នាំនេះ'];
  static const _dayLabels = [
    'ចន្ទ',
    'អង្គារ',
    'ពុធ',
    'ព្រហ',
    'សុក្រ',
    'សៅរ៍',
    'អាទិត្យ',
  ];

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final now = DateTime.now();
    final bookings = ref
        .watch(appDataProvider)
        .bookings
        .where((b) => b.salonId == salon.id && b.status != BookingStatus.cancelled)
        .where((b) {
      final diff = now.difference(b.appointmentDate).inDays.abs();
      return switch (_period) {
        'សប្តាហ៍នេះ' => diff <= 7,
        'ខែនេះ' =>
          b.appointmentDate.year == now.year &&
              b.appointmentDate.month == now.month,
        _ => b.appointmentDate.year == now.year,
      };
    }).toList();

    final totalUsd = bookings.fold<double>(0, (s, b) => s + b.totalUsd);

    final dailyCounts = List<int>.filled(7, 0);
    for (final b in bookings) {
      final idx = (b.appointmentDate.weekday - 1).clamp(0, 6);
      dailyCounts[idx]++;
    }
    final maxCount = dailyCounts.reduce((a, b) => a > b ? a : b);

    final serviceStats = <String, ({int count, double total})>{};
    for (final b in bookings) {
      final prev = serviceStats[b.serviceNameKm];
      serviceStats[b.serviceNameKm] = (
        count: (prev?.count ?? 0) + 1,
        total: (prev?.total ?? 0) + b.totalUsd,
      );
    }
    final topServices = serviceStats.entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ប្រាក់ចំណូល និងការវិភាគ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppPillButton(
              label: 'ការដកប្រាក់',
              expanded: false,
              onPressed: () => context.push('/owner/payout-khqr'),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _periods.map((p) {
              final selected = _period == p;
              return Material(
                color:
                    selected ? AppColors.primary : AppColors.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.outline,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  onTap: () => setState(() => _period = p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      p,
                      style: AppTypography.labelSmall.copyWith(
                        color: selected
                            ? AppColors.onPrimary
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ចំណូលសរុប',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                      ),
                      child: Text(
                        '${bookings.length} ការកក់',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.onPrimarySoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatUsd(totalUsd),
                  style: AppTypography.mono(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentText,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatKhr(totalUsd),
                  style: AppTypography.mono(
                    fontSize: 13,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ការកក់ប្រចាំថ្ងៃ', style: AppTypography.titleMedium),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (i) {
                      final count = dailyCounts[i];
                      final ratio = maxCount > 0 ? count / maxCount : 0.15;
                      final isPeak = maxCount > 0 && count == maxCount;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: ratio.clamp(0.15, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isPeak
                                          ? AppColors.primary
                                          : AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _dayLabels[i],
                                style: AppTypography.labelSmall.copyWith(
                                  fontSize: 11,
                                  color: isPeak
                                      ? AppColors.accentText
                                      : AppColors.onSurfaceMuted,
                                  fontWeight: isPeak
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('សេវាកម្មពេញនិយម', style: AppTypography.titleMedium),
                const SizedBox(height: 12),
                if (topServices.isEmpty)
                  Text(
                    'មិនទាន់មានទិន្នន័យការកក់នៅឡើយទេ។',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  )
                else
                  for (var i = 0; i < topServices.take(5).length; i++) ...[
                    if (i > 0)
                      const Divider(height: 16, color: AppColors.outline),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                topServices[i].key,
                                style: AppTypography.titleMedium,
                              ),
                              Text(
                                '${topServices[i].value.count} ការកក់',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatUsd(
                            topServices[i].value.total,
                          ),
                          style: AppTypography.mono(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentText,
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
