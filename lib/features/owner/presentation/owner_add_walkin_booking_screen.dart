import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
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
  String _timeSlot = '14:00';
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final salon = ref.watch(ownerSalonProvider);
    final services =
        data.services.where((s) => s.salonId == salon.id).toList();
    final staff = data.staff.where((st) => st.salonId == salon.id).toList();
    final selectedService = services.firstWhere(
      (s) => s.id == _serviceId,
      orElse: () => services.first,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'បន្ថែមការកក់ Walk-in'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះអតិថិជន',
            hintText: 'ឧ. លី ណារី',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទ',
            hintText: '012 345 678',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 18),
          Text('សេវាកម្ម', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: services.map((s) {
              return ChoiceChip(
                label: Text('${s.nameKm} (${CurrencyFormatter.formatUsd(s.priceUsd)})'),
                selected: selectedService.id == s.id,
                onSelected: (_) => setState(() => _serviceId = s.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('ជាងជំនាញ', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: staff.map((st) {
              return ChoiceChip(
                label: Text(st.name),
                selected: _staffId == st.id,
                onSelected: (_) => setState(() => _staffId = st.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('ម៉ោងណាត់', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['10:00', '11:30', '14:00', '15:30', '17:00'].map((t) {
              return ChoiceChip(
                label: Text(t),
                selected: _timeSlot == t,
                onSelected: (_) => setState(() => _timeSlot = t),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('វិធីសាស្ត្របង់ប្រាក់', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('សាច់ប្រាក់ (Cash)'),
                  selected: _paymentMethod == PaymentMethod.cash,
                  onSelected: (_) =>
                      setState(() => _paymentMethod = PaymentMethod.cash),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Text('KHQR'),
                  selected: _paymentMethod == PaymentMethod.khqr,
                  onSelected: (_) =>
                      setState(() => _paymentMethod = PaymentMethod.khqr),
                ),
              ),
            ],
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
            label: 'រក្សាទុកការកក់ Walk-in',
            onPressed: () {
              final selectedStaff =
                  staff.where((st) => st.id == _staffId).firstOrNull;
              ref.read(appDataProvider.notifier).createWalkInBooking(
                    salonId: salon.id,
                    walkInName: _nameCtrl.text.trim().isEmpty
                        ? 'អតិថិជន Walk-in'
                        : _nameCtrl.text.trim(),
                    walkInPhone: _phoneCtrl.text.trim(),
                    service: selectedService,
                    staff: selectedStaff,
                    timeSlot: _timeSlot,
                    paymentMethod: _paymentMethod,
                  );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
