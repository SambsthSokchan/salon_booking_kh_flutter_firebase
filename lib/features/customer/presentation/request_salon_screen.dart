import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class RequestSalonScreen extends ConsumerStatefulWidget {
  const RequestSalonScreen({super.key});

  @override
  ConsumerState<RequestSalonScreen> createState() => _RequestSalonScreenState();
}

class _RequestSalonScreenState extends ConsumerState<RequestSalonScreen> {
  final _nameCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _districtCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ស្នើសុំបន្ថែមហាងថ្មី'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'ស្គាល់ហាងកាត់សក់ ឬស្ប៉ាល្អៗដែលមិនទាន់មាននៅលើ SalonBookingKH មែនទេ?',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _nameCtrl,
            label: 'ឈ្មោះហាង',
            hintText: 'ឧ. Rose Beauty Studio',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _districtCtrl,
            label: 'ខណ្ឌ / ទីតាំង',
            hintText: 'ឧ. បឹងកេងកង ១ ភ្នំពេញ',
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'លេខទូរស័ព្ទហាង (ប្រសិនបើមាន)',
            keyboardType: TextInputType.phone,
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
            label: 'ផ្ញើសំណើ',
            onPressed: () {
              ref.read(appDataProvider.notifier).submitSalonRequest(
                    '${_nameCtrl.text.trim()} - ${_districtCtrl.text.trim()}',
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('សូមអរគុណ! យើងបានទទួលសំណើរបស់អ្នក។')),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
