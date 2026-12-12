import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/salon_service.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerAddWalkinBookingScreen extends ConsumerStatefulWidget {
  const OwnerAddWalkinBookingScreen({super.key});

  @override
  ConsumerState<OwnerAddWalkinBookingScreen> createState() =>
      _OwnerAddWalkinBookingScreenState();
}

class _OwnerAddWalkinBookingScreenState
    extends ConsumerState<OwnerAddWalkinBookingScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _serviceId;
  String? _staffId;
  DateTime _selectedDate = DateTime.now();
  String _timeSlot = '14:00';
  bool _isPaid = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final parts = _timeSlot.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.firstOrNull ?? '') ?? 14,
        minute: int.tryParse(parts.elementAtOrNull(1) ?? '') ?? 0,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _timeSlot =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final services =
        data.services.where((s) => s.salonId == salon.id).toList();
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();
    final fallbackService = services.isNotEmpty
        ? services.firstWhere(
            (s) => s.id == _serviceId,
            orElse: () => services.first,
          )
        : SalonService(
            id: 'srv_walkin',
            salonId: salon.id,
            nameKm: 'សេវាកម្មទូទៅ',
            nameEn: 'General Service',
            categoryKm: 'កាត់សក់',
            priceUsd: 10,
            durationMinutes: 45,
          );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បន្ថែមការកក់ដោយផ្ទាល់'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះអតិថិជន',
            hintText: 'ឧ. សុខា ចាន់',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទ (ស្រេចចិត្ត)',
            hintText: '012 345 678',
            keyboardType: TextInputType.phone,
          ),
          if (services.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('សេវាកម្ម', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: services.map((s) {
                final selected = fallbackService.id == s.id;
                return _WalkinPillChip(
                  label:
                      '${s.nameKm} (${CurrencyFormatter.formatUsd(s.priceUsd)})',
                  selected: selected,
                  onTap: () => setState(() => _serviceId = s.id),
                );
              }).toList(),
            ),
          ],
          if (staff.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('បុគ្គលិក', style: AppTypography.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...staff.map(
                  (st) => _WalkinPillChip(
                    label: st.name,
                    selected: _staffId == st.id,
                    onTap: () => setState(() => _staffId = st.id),
                  ),
                ),
                _WalkinPillChip(
                  label: 'បុគ្គលិកទំនេរ',
                  selected: _staffId == null,
                  onTap: () => setState(() => _staffId = null),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('កាលបរិច្ឆេទ', style: AppTypography.labelMedium),
                    const SizedBox(height: 6),
                    Material(
                      color: AppColors.surfaceContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusInput),
                        side: const BorderSide(color: AppColors.inputBorder),
                      ),
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusInput),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                  style: AppTypography.bodyMedium,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ម៉ោង', style: AppTypography.labelMedium),
                    const SizedBox(height: 6),
                    Material(
                      color: AppColors.surfaceContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusInput),
                        side: const BorderSide(color: AppColors.inputBorder),
                      ),
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusInput),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _timeSlot,
                                  style: AppTypography.mono(),
                                ),
                              ),
                              const Icon(
                                Icons.access_time_rounded,
                                size: 16,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Text('ការទូទាត់', style: AppTypography.titleMedium),
                const Spacer(),
                _WalkinPillChip(
                  label: 'មិនទាន់បង់',
                  selected: !_isPaid,
                  onTap: () => setState(() => _isPaid = false),
                ),
                const SizedBox(width: 8),
                _WalkinPillChip(
                  label: 'បានបង់រួច',
                  selected: _isPaid,
                  onTap: () => setState(() => _isPaid = true),
                ),
              ],
            ),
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
          child: Center(
            heightFactor: 1,
            child: AppPillButton(
              label: 'បន្ថែមទៅកាលវិភាគ',
              expanded: false,
              onPressed: () {
                final selectedStaff =
                    staff.where((st) => st.id == _staffId).firstOrNull;
                ref.read(appDataProvider.notifier).createWalkInBooking(
                      salonId: salon.id,
                      walkInName: _nameCtrl.text.trim().isEmpty
                          ? 'អតិថិជន Walk-in'
                          : _nameCtrl.text.trim(),
                      walkInPhone: _phoneCtrl.text.trim(),
                      service: fallbackService,
                      staff: selectedStaff,
                      timeSlot: _timeSlot,
                      paymentMethod:
                          _isPaid ? PaymentMethod.khqr : PaymentMethod.cash,
                    );
                context.pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WalkinPillChip extends StatelessWidget {
  const _WalkinPillChip({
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
      color: selected ? AppColors.primary : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
