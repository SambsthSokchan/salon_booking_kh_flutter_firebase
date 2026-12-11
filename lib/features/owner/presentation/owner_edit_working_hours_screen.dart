import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/salon.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerEditWorkingHoursScreen extends ConsumerStatefulWidget {
  const OwnerEditWorkingHoursScreen({super.key});

  @override
  ConsumerState<OwnerEditWorkingHoursScreen> createState() =>
      _OwnerEditWorkingHoursScreenState();
}

class _OwnerEditWorkingHoursScreenState
    extends ConsumerState<OwnerEditWorkingHoursScreen> {
  late List<SalonWorkingDay> _days;

  @override
  void initState() {
    super.initState();
    _days = List.of(ref.read(ownerSalonProvider).workingDays);
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ម៉ោងធ្វើការប្រចាំសប្តាហ៍'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _days.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final d = _days[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.dayLabelKm, style: AppTypography.titleMedium),
                      Text(
                        d.isOpen ? '${d.openTime} - ${d.closeTime}' : 'បិទ',
                        style: AppTypography.mono(
                          fontSize: 13,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: d.isOpen,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) {
                    setState(() {
                      _days[i] = d.copyWith(isOpen: v);
                    });
                  },
                ),
              ],
            ),
          );
        },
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
            label: 'រក្សាទុកម៉ោងធ្វើការ',
            onPressed: () {
              ref
                  .read(appDataProvider.notifier)
                  .updateWorkingHours(salon.id, _days);
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
