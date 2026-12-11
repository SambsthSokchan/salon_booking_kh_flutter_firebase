import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class BookAppointmentScreen extends ConsumerStatefulWidget {
  const BookAppointmentScreen({super.key, required this.salonId});

  final String salonId;

  @override
  ConsumerState<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  String? _selectedServiceId;
  String? _selectedStaffId;
  int _selectedDayOffset = 1;
  String _selectedTime = '10:30';
  final _notesCtrl = TextEditingController();

  static const _timeSlots = [
    '09:00',
    '10:30',
    '13:00',
    '14:30',
    '16:00',
    '17:30',
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = data.salons.firstWhere(
      (s) => s.id == widget.salonId,
      orElse: () => data.salons.first,
    );
    final services = data.services
        .where((s) => s.salonId == salon.id && s.isActive)
        .toList();
    final fallbackServices =
        services.isEmpty ? data.services.take(2).toList() : services;
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();

    final selectedService = fallbackServices.firstWhere(
      (s) => s.id == _selectedServiceId,
      orElse: () => fallbackServices.first,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'កក់ការណាត់ជួប'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(salon.nameKm, style: AppTypography.titleLarge),
          Text(salon.addressKm, style: AppTypography.bodySmall),
          const SizedBox(height: 18),
          Text('ជ្រើសរើសសេវាកម្ម', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          ...fallbackServices.map((srv) {
            final isSelected = srv.id == selectedService.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedServiceId = srv.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primarySoft.withValues(alpha: 0.45)
                      : AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.outline,
                    width: isSelected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.onPrimarySoft
                          : AppColors.onSurfaceMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(srv.nameKm, style: AppTypography.titleMedium),
                          Text(
                            '${srv.durationMinutes} នាទី',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatDual(srv.priceUsd, separator: '\n'),
                      textAlign: TextAlign.end,
                      style: AppTypography.mono(fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (staff.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('ជ្រើសរើសជាង (ជាជម្រើស)', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('ជាងណាក៏បាន'),
                  selected: _selectedStaffId == null,
                  onSelected: (_) => setState(() => _selectedStaffId = null),
                ),
                ...staff.map(
                  (st) => ChoiceChip(
                    label: Text(st.name),
                    selected: _selectedStaffId == st.id,
                    onSelected: (_) => setState(() => _selectedStaffId = st.id),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Text('ជ្រើសរើសថ្ងៃណាត់', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: List.generate(4, (i) {
              final offset = i;
              final date = DateTime.now().add(Duration(days: offset));
              final label = offset == 0
                  ? 'ថ្ងៃនេះ'
                  : offset == 1
                      ? 'ថ្ងៃស្អែក'
                      : '${date.day}/${date.month}';
              final selected = _selectedDayOffset == offset;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedDayOffset = offset),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          Text('ជ្រើសរើសម៉ោង', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _timeSlots.map((slot) {
              return ChoiceChip(
                label: Text(slot),
                selected: _selectedTime == slot,
                onSelected: (_) => setState(() => _selectedTime = slot),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _notesCtrl,
            label: 'កំណត់ចំណាំបន្ថែម',
            hintText: 'ឧ. ចង់កាត់ម៉ូដសក់ខ្លី...',
            maxLines: 2,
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
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('តម្លៃសរុប', style: AppTypography.bodySmall),
                  Text(
                    CurrencyFormatter.formatDual(selectedService.priceUsd),
                    style: AppTypography.mono(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentText,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AppPillButton(
                  label: 'បន្តទៅការបង់ប្រាក់',
                  onPressed: () {
                    ref.read(bookingDraftProvider.notifier).state =
                        BookingDraft(
                      salonId: salon.id,
                      serviceId: selectedService.id,
                      staffId: _selectedStaffId,
                      date: DateTime.now()
                          .add(Duration(days: _selectedDayOffset)),
                      timeSlot: _selectedTime,
                      notes: _notesCtrl.text.trim(),
                    );
                    context.push('/customer/payment-khqr');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
