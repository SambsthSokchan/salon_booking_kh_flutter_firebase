import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';

class _CustomerSummary {
  const _CustomerSummary({
    required this.name,
    required this.phone,
    required this.visits,
    required this.totalUsd,
  });

  final String name;
  final String phone;
  final int visits;
  final double totalUsd;

  bool get isVip => visits >= 5;
}

class OwnerCustomerDirectoryScreen extends ConsumerStatefulWidget {
  const OwnerCustomerDirectoryScreen({super.key});

  @override
  ConsumerState<OwnerCustomerDirectoryScreen> createState() =>
      _OwnerCustomerDirectoryScreenState();
}

class _OwnerCustomerDirectoryScreenState
    extends ConsumerState<OwnerCustomerDirectoryScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'ទាំងអស់';

  static const _filters = ['ទាំងអស់', 'VIP (5+ ដង)', 'ថ្មីៗ'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'អ';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}';
    }
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final bookings = ref
        .watch(appDataProvider)
        .bookings
        .where(
          (b) => b.salonId == salon.id && b.status != BookingStatus.cancelled,
        )
        .toList();

    final grouped = <String, _CustomerSummary>{};
    for (final b in bookings) {
      final key = b.displayCustomerName;
      final prev = grouped[key];
      grouped[key] = _CustomerSummary(
        name: key,
        phone: b.displayCustomerPhone.isNotEmpty
            ? b.displayCustomerPhone
            : (prev?.phone ?? 'អតិថិជនតាមកម្មវិធី'),
        visits: (prev?.visits ?? 0) + 1,
        totalUsd: (prev?.totalUsd ?? 0) + b.totalUsd,
      );
    }

    final allCustomers = grouped.values.toList()
      ..sort((a, b) => b.totalUsd.compareTo(a.totalUsd));

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = allCustomers.where((c) {
      if (_filter == 'VIP (5+ ដង)' && !c.isVip) return false;
      if (_filter == 'ថ្មីៗ' && c.visits > 1) return false;
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.phone.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'អតិថិជនរបស់ខ្ញុំ',
                        style: AppTypography.headlineLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'អតិថិជនសរុប ${allCustomers.length} នាក់',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ស្វែងរកឈ្មោះ ឬលេខទូរស័ព្ទអតិថិជន...',
                hintStyle: AppTypography.bodySmall.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.onSurfaceMuted,
                  size: 20,
                ),
                filled: true,
                fillColor: AppColors.surfaceContainer,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _filters.map((f) {
                final selected = _filter == f;
                return Material(
                  color:
                      selected ? AppColors.primary : AppColors.surfaceContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.outline,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    onTap: () => setState(() => _filter = f),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        f,
                        style: AppTypography.labelSmall.copyWith(
                          color: selected
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Text(
                  'មិនទាន់មានអតិថិជននៅឡើយទេ។',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              )
            else
              ...filtered.map(
                (c) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppColors.radiusCard),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          _initials(c.name),
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.onPrimarySoft,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    c.name,
                                    style: AppTypography.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (c.isVip) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(
                                        AppColors.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      'VIP',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.onPrimarySoft,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${c.phone} · មក ${c.visits} ដង',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatUsd(c.totalUsd),
                        style: AppTypography.mono(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
