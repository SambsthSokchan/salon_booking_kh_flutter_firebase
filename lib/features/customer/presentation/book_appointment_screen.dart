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
  late DateTime _selectedDate;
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
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      helpText: 'ជ្រើសរើសថ្ងៃណាត់',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _pickCustomTime() async {
    final parts = _selectedTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.firstOrNull ?? '') ?? 10,
      minute: int.tryParse(parts.elementAtOrNull(1) ?? '') ?? 30,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'ជ្រើសរើសម៉ោងណាត់',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = data.salons.where((s) => s.id == widget.salonId).firstOrNull ??
        data.salons.firstOrNull;
    if (salon == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'កក់ការណាត់ជួប'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final services = data.services
        .where((s) => s.salonId == salon.id && s.isActive)
        .toList();
    final fallbackServices =
        services.isEmpty ? data.services.take(2).toList() : services;
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();

    final selectedService = fallbackServices
            .where((s) => s.id == _selectedServiceId)
            .firstOrNull ??
        fallbackServices.firstOrNull;
    if (selectedService == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'កក់ការណាត់ជួប'),
        body: Center(
          child: Text('ហាងនេះមិនទាន់មានសេវាកម្មនៅឡើយទេ។'),
        ),
      );
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ជ្រើសរើសថ្ងៃណាត់', style: AppTypography.titleMedium),
              TextButton.icon(
                onPressed: _pickCustomDate,
                icon: const Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: AppColors.accentText,
                ),
                label: Text(
                  'កំណត់ថ្ងៃ',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.accentText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Builder(
            builder: (context) {
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final quickDates = List.generate(
                4,
                (i) => today.add(Duration(days: i)),
              );
              final isCustomDate =
                  !quickDates.any((d) => _isSameDay(d, _selectedDate));
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...List.generate(quickDates.length, (i) {
                    final date = quickDates[i];
                    final label = i == 0
                        ? 'ថ្ងៃនេះ'
                        : i == 1
                            ? 'ថ្ងៃស្អែក'
                            : '${date.day}/${date.month}';
                    return ChoiceChip(
                      label: Text(label),
                      selected: _isSameDay(date, _selectedDate),
                      onSelected: (_) => setState(() => _selectedDate = date),
                    );
                  }),
                  if (isCustomDate)
                    ChoiceChip(
                      label: Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      ),
                      selected: true,
                      onSelected: (_) => _pickCustomDate(),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ជ្រើសរើសម៉ោង', style: AppTypography.titleMedium),
              TextButton.icon(
                onPressed: _pickCustomTime,
                icon: const Icon(
                  Icons.access_time_rounded,
                  size: 18,
                  color: AppColors.accentText,
                ),
                label: Text(
                  'កំណត់ម៉ោង',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.accentText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._timeSlots.map((slot) {
                return ChoiceChip(
                  label: Text(slot),
                  selected: _selectedTime == slot,
                  onSelected: (_) => setState(() => _selectedTime = slot),
                );
              }),
              if (!_timeSlots.contains(_selectedTime))
                ChoiceChip(
                  label: Text(_selectedTime),
                  selected: true,
                  onSelected: (_) => _pickCustomTime(),
                ),
            ],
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
                      date: _selectedDate,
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
