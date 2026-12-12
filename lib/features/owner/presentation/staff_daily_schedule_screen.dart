import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/booking_status_badge.dart';

class StaffDailyScheduleScreen extends ConsumerStatefulWidget {
  const StaffDailyScheduleScreen({super.key});

  @override
  ConsumerState<StaffDailyScheduleScreen> createState() =>
      _StaffDailyScheduleScreenState();
}

class _StaffDailyScheduleScreenState
    extends ConsumerState<StaffDailyScheduleScreen> {
  String? _selectedStaffId;
  DateTime _selectedDate = DateTime.now();

  static const _slots = ['09:00', '10:30', '12:00', '13:30', '15:00', '16:30'];

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final staff = data.staff.where((s) => s.salonId == salon.id).toList();
    final bookings = data.bookings.where((b) {
      if (b.salonId != salon.id) return false;
      if (_selectedStaffId != null && b.staffId != _selectedStaffId) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'កាលវិភាគបុគ្គលិក',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (picked != null && mounted) {
                  setState(() => _selectedDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(AppColors.radiusPill),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_selectedDate.day}/${_selectedDate.month}',
                      style: AppTypography.labelSmall,
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _StaffFilterPill(
                  label: 'បុគ្គលិកទាំងអស់',
                  selected: _selectedStaffId == null,
                  onTap: () => setState(() => _selectedStaffId = null),
                ),
                ...staff.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _StaffFilterPill(
                      label: st.name,
                      selected: _selectedStaffId == st.id,
                      onTap: () => setState(() => _selectedStaffId = st.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: _slots.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final slot = _slots[i];
                if (slot == '12:00') {
                  return Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(
                          slot,
                          style: AppTypography.mono(
                            fontSize: 12,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusPill),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'សម្រាកអាហារថ្ងៃត្រង់',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.onPrimarySoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '12:00 - 13:00',
                                style: AppTypography.mono(
                                  fontSize: 11,
                                  color: AppColors.onPrimarySoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final match = bookings
                    .where((b) => b.timeSlot == slot)
                    .cast<Booking?>()
                    .firstOrNull;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 48,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          slot,
                          style: AppTypography.mono(
                            fontSize: 12,
                            color: match != null
                                ? AppColors.accentText
                                : AppColors.onSurfaceMuted,
                            fontWeight: match != null
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: match == null
                          ? Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusCard,
                                ),
                                border: Border.all(color: AppColors.outline),
                              ),
                              child: Center(
                                child: Text(
                                  'ទំនេរ',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusCard,
                                ),
                                border: const Border(
                                  left: BorderSide(
                                    color: AppColors.primary,
                                    width: 4,
                                  ),
                                  top: BorderSide(color: AppColors.outline),
                                  right: BorderSide(color: AppColors.outline),
                                  bottom: BorderSide(color: AppColors.outline),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          match.displayCustomerName,
                                          style: AppTypography.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${match.serviceNameKm} (${match.durationMinutes} នាទី)',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                            color: AppColors.onSurfaceMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  BookingStatusBadge(status: match.status),
                                ],
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffFilterPill extends StatelessWidget {
  const _StaffFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primarySoft : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.onPrimarySoft : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
