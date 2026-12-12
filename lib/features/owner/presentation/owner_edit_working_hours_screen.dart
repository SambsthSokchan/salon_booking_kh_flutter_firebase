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
  bool _sameEveryDay = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _days = List.of(ref.read(ownerSalonProvider).workingDays);
    _sameEveryDay = _days.isNotEmpty &&
        _days.every(
          (d) => d.isOpen && d.openTime == '09:00' && d.closeTime == '20:00',
        );
  }

  TimeOfDay _parseTime(String hhmm, TimeOfDay fallback) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return fallback;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return fallback;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDayHours(int index) async {
    final d = _days[index];
    if (!d.isOpen) return;

    final pickedOpen = await showTimePicker(
      context: context,
      initialTime: _parseTime(d.openTime, const TimeOfDay(hour: 9, minute: 0)),
      helpText: 'ជ្រើសរើសម៉ោងបើក (${d.dayLabelKm})',
    );
    if (pickedOpen == null || !mounted) return;

    final pickedClose = await showTimePicker(
      context: context,
      initialTime:
          _parseTime(d.closeTime, const TimeOfDay(hour: 20, minute: 0)),
      helpText: 'ជ្រើសរើសម៉ោងបិទ (${d.dayLabelKm})',
    );
    if (pickedClose == null || !mounted) return;

    setState(() {
      _sameEveryDay = false;
      _days[index] = d.copyWith(
        openTime: _formatTime(pickedOpen),
        closeTime: _formatTime(pickedClose),
      );
    });
  }

  void _toggleSameEveryDay(bool value) {
    setState(() {
      _sameEveryDay = value;
      if (value) {
        _days = _days
            .map(
              (d) => d.copyWith(
                isOpen: true,
                openTime: '09:00',
                closeTime: '20:00',
              ),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ម៉ោងធ្វើការ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                      Text(
                        'ម៉ោងដូចគ្នារៀងរាល់ថ្ងៃ',
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'អនុវត្ត 09:00 – 20:00 សម្រាប់គ្រប់ថ្ងៃ',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _sameEveryDay,
                  activeThumbColor: AppColors.primary,
                  onChanged: _toggleSameEveryDay,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _days.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.outline,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _days[i].dayLabelKm,
                            style: AppTypography.titleMedium,
                          ),
                        ),
                        Material(
                          color: AppColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusPill),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusPill),
                            onTap: _days[i].isOpen
                                ? () => _pickDayHours(i)
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Text(
                                _days[i].isOpen
                                    ? '${_days[i].openTime} - ${_days[i].closeTime}'
                                    : 'បិទ',
                                style: AppTypography.mono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _days[i].isOpen
                                      ? AppColors.onSurface
                                      : AppColors.onSurfaceMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Switch(
                          value: _days[i].isOpen,
                          activeThumbColor: AppColors.primary,
                          onChanged: (v) {
                            setState(() {
                              _sameEveryDay = false;
                              _days[i] = _days[i].copyWith(isOpen: v);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Center(
            heightFactor: 1,
            child: AppPillButton(
              label: _isSaving ? 'កំពុងរក្សាទុក...' : 'រក្សាទុកម៉ោងធ្វើការ',
              expanded: false,
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      try {
                        await ref
                            .read(appDataProvider.notifier)
                            .updateWorkingHours(salon.id, _days);
                        if (context.mounted) context.pop();
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSaving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('មិនអាចរក្សាទុកម៉ោងធ្វើការបានទេ: $e'),
                            ),
                          );
                        }
                      }
                    },
            ),
          ),
        ),
      ),
    );
  }
}
