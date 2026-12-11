import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class NearbySalonsMapScreen extends ConsumerStatefulWidget {
  const NearbySalonsMapScreen({super.key});

  @override
  ConsumerState<NearbySalonsMapScreen> createState() =>
      _NearbySalonsMapScreenState();
}

class _NearbySalonsMapScreenState extends ConsumerState<NearbySalonsMapScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final salons = ref.watch(filteredSalonsProvider);
    final selectedSalon = salons.isNotEmpty
        ? salons[_selectedIndex.clamp(0, salons.length - 1)]
        : null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ផែនទីហាងជិតអ្នក'),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                  ),
                  child: CustomPaint(
                    painter: _MapGridPainter(),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 16,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(AppColors.radiusPill),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.my_location_rounded,
                                  size: 16,
                                  color: AppColors.accentText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'ភ្នំពេញ (${salons.length} ហាង)',
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ...List.generate(salons.length, (i) {
                          final salon = salons[i];
                          final isSelected = i == _selectedIndex;
                          final offsets = [
                            const Offset(0.45, 0.35),
                            const Offset(0.25, 0.52),
                            const Offset(0.68, 0.48),
                            const Offset(0.38, 0.22),
                            const Offset(0.62, 0.68),
                          ];
                          final pos = offsets[i % offsets.length];
                          return Align(
                            alignment: Alignment(
                              pos.dx * 2 - 1,
                              pos.dy * 2 - 1,
                            ),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedIndex = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppColors.radiusPill,
                                  ),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.onPrimarySoft
                                        : AppColors.outline,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.spa_rounded,
                                      size: 14,
                                      color: isSelected
                                          ? AppColors.onPrimary
                                          : AppColors.accentText,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      salon.rating.toStringAsFixed(1),
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (selectedSalon != null)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainer,
                border: Border(top: BorderSide(color: AppColors.outline)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedSalon.nameKm,
                                style: AppTypography.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${selectedSalon.district} • ${selectedSalon.distanceKm} គ.ម • ★ ${selectedSalon.rating}',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          selectedSalon.priceTier,
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.accentText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppPillButton(
                            label: 'មើលព័ត៌មានហាង',
                            variant: AppPillButtonVariant.outlined,
                            onPressed: () => context
                                .push('/customer/salon/${selectedSalon.id}'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppPillButton(
                            label: 'កក់ឥឡូវនេះ',
                            onPressed: () => context
                                .push('/customer/book/${selectedSalon.id}'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.outline.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
