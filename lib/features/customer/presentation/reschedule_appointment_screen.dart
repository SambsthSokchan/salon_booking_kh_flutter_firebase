import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class RescheduleAppointmentScreen extends ConsumerStatefulWidget {
  const RescheduleAppointmentScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<RescheduleAppointmentScreen> createState() =>
      _RescheduleAppointmentScreenState();
}

class _RescheduleAppointmentScreenState
    extends ConsumerState<RescheduleAppointmentScreen> {
  int _dayOffset = 2;
  String _timeSlot = '14:30';

  static const _slots = ['09:00', '10:30', '13:00', '14:30', '16:00', '17:30'];

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(appDataProvider).bookings;
    final booking = bookings.where((b) => b.id == widget.bookingId).firstOrNull ??
        bookings.firstOrNull;
    if (booking == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'ផ្លាស់ប្តូរម៉ោងណាត់'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផ្លាស់ប្តូរម៉ោងណាត់'),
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
                Text(booking.salonNameKm, style: AppTypography.titleMedium),
                Text(booking.serviceNameKm, style: AppTypography.bodySmall),
                const SizedBox(height: 6),
                Text(
                  'ម៉ោងចាស់: ${booking.timeSlot}',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.accentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('ជ្រើសរើសថ្ងៃថ្មី', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: List.generate(4, (i) {
              final offset = i + 1;
              final d = DateTime.now().add(Duration(days: offset));
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                  child: ChoiceChip(
                    label: Text('${d.day}/${d.month}'),
                    selected: _dayOffset == offset,
                    onSelected: (_) => setState(() => _dayOffset = offset),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          Text('ជ្រើសរើសម៉ោងថ្មី', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map((slot) {
              return ChoiceChip(
                label: Text(slot),
                selected: _timeSlot == slot,
                onSelected: (_) => setState(() => _timeSlot = slot),
              );
            }).toList(),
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
            label: 'បញ្ជាក់ការផ្លាស់ប្តូរ',
            onPressed: () {
              ref.read(appDataProvider.notifier).rescheduleBooking(
                    bookingId: booking.id,
                    newDate: DateTime.now().add(Duration(days: _dayOffset)),
                    newTimeSlot: _timeSlot,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('បានផ្លាស់ប្តូរម៉ោងណាត់ដោយជោគជ័យ!')),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
