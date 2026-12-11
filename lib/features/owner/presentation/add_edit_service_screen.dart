import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon_service.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class AddEditServiceScreen extends ConsumerStatefulWidget {
  const AddEditServiceScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  ConsumerState<AddEditServiceScreen> createState() =>
      _AddEditServiceScreenState();
}

class _AddEditServiceScreenState extends ConsumerState<AddEditServiceScreen> {
  late TextEditingController _nameKmCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _durationCtrl;
  String _category = 'កាត់សក់';
  SalonService? _existing;

  @override
  void initState() {
    super.initState();
    final services = ref.read(appDataProvider).services;
    if (widget.serviceId != null) {
      _existing =
          services.where((s) => s.id == widget.serviceId).firstOrNull;
    }
    _nameKmCtrl = TextEditingController(text: _existing?.nameKm ?? '');
    _priceCtrl = TextEditingController(
      text: _existing != null ? _existing!.priceUsd.toStringAsFixed(0) : '15',
    );
    _durationCtrl = TextEditingController(
      text: _existing != null ? '${_existing!.durationMinutes}' : '45',
    );
    if (_existing != null) _category = _existing!.categoryKm;
  }

  @override
  void dispose() {
    _nameKmCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: _existing == null ? 'បន្ថែមសេវាកម្មថ្មី' : 'កែប្រែសេវាកម្ម',
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: _nameKmCtrl,
            label: 'ឈ្មោះសេវាកម្ម (ខ្មែរ)',
            hintText: 'ឧ. កាត់សក់ និងផ្លុំម៉ូដ',
          ),
          const SizedBox(height: 16),
          Text('ប្រភេទសេវាកម្ម', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                kServiceCategories.where((c) => c != 'ទាំងអស់').map((cat) {
              return ChoiceChip(
                label: Text(cat),
                selected: _category == cat,
                onSelected: (_) => setState(() => _category = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _priceCtrl,
            label: 'តម្លៃ (USD)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _durationCtrl,
            label: 'រយៈពេល (នាទី)',
            keyboardType: TextInputType.number,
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
            label: 'រក្សាទុកសេវាកម្ម',
            onPressed: () {
              final service = SalonService(
                id: _existing?.id ??
                    'srv_${DateTime.now().millisecondsSinceEpoch}',
                salonId: salon.id,
                nameKm: _nameKmCtrl.text.trim().isEmpty
                    ? 'សេវាកម្មថ្មី'
                    : _nameKmCtrl.text.trim(),
                nameEn: _existing?.nameEn ?? 'Salon Service',
                categoryKm: _category,
                priceUsd: double.tryParse(_priceCtrl.text.trim()) ?? 15,
                durationMinutes:
                    int.tryParse(_durationCtrl.text.trim()) ?? 45,
              );
              ref.read(appDataProvider.notifier).upsertService(service);
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
