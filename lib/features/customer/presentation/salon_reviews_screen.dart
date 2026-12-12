import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class SalonReviewsScreen extends ConsumerWidget {
  const SalonReviewsScreen({super.key, required this.salonId});

  final String salonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider);
    final salon = data.salons.where((s) => s.id == salonId).firstOrNull ??
        data.salons.firstOrNull;
    if (salon == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'មតិយោបល់អតិថិជន'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final reviews = data.reviews.where((r) => r.salonId == salon.id).toList();
    final reviewCount = reviews.isNotEmpty ? reviews.length : salon.reviewCount;
    final avgRating = reviews.isNotEmpty
        ? reviews.fold<double>(0, (s, r) => s + r.rating) / reviews.length
        : salon.rating;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'មតិយោបល់អតិថិជន'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: AppTypography.displayLarge,
                    ),
                    Text(
                      '$reviewCount មតិយោបល់',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(salon.nameKm, style: AppTypography.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(
                          5,
                          (_) => const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Color(0xFFE5A00D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'មិនទាន់មានមតិយោបល់សម្រាប់ហាងនេះទេ។',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            )
          else
            ...reviews.map(
              (rev) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppColors.radiusCard),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(rev.customerName, style: AppTypography.titleMedium),
                        Text(rev.dateLabel, style: AppTypography.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xFFE5A00D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${rev.rating} • ${rev.serviceNameKm}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(rev.commentKm, style: AppTypography.bodyMedium),
                    if (rev.ownerReplyKm != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusDefault),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ការឆ្លើយតបពីម្ចាស់ហាង',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(rev.ownerReplyKm!,
                                style: AppTypography.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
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
          child: AppPillButton(
            label: 'សរសេរមតិវាយតម្លៃ',
            onPressed: () => _showReviewSheet(context, ref, salon.id),
          ),
        ),
      ),
    );
  }

  void _showReviewSheet(BuildContext context, WidgetRef ref, String targetSalonId) {
    final services = ref
        .read(appDataProvider)
        .services
        .where((s) => s.salonId == targetSalonId && s.isActive)
        .toList();
    final defaultServiceName =
        services.isNotEmpty ? services.first.nameKm : 'សេវាកម្មទូទៅ';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppColors.radiusXl),
        ),
      ),
      builder: (sheetCtx) => _QuickReviewSheet(
        salonId: targetSalonId,
        serviceNameKm: defaultServiceName,
      ),
    );
  }
}

class _QuickReviewSheet extends ConsumerStatefulWidget {
  const _QuickReviewSheet({
    required this.salonId,
    required this.serviceNameKm,
  });

  final String salonId;
  final String serviceNameKm;

  @override
  ConsumerState<_QuickReviewSheet> createState() => _QuickReviewSheetState();
}

class _QuickReviewSheetState extends ConsumerState<_QuickReviewSheet> {
  double _rating = 5;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('វាយតម្លៃហាង', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = star.toDouble()),
                icon: Icon(
                  star <= _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 36,
                  color: const Color(0xFFE5A00D),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _commentCtrl,
            label: 'មតិយោបល់របស់អ្នក',
            hintText: 'ចែករំលែកបទពិសោធន៍សេវាកម្មនៅហាងនេះ...',
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          AppPillButton(
            label: 'ផ្ញើមតិវាយតម្លៃ',
            onPressed: () {
              final text = _commentCtrl.text.trim().isEmpty
                  ? 'សេវាកម្មល្អ និងមានផាសុកភាព!'
                  : _commentCtrl.text.trim();
              ref.read(appDataProvider.notifier).addReview(
                    salonId: widget.salonId,
                    serviceNameKm: widget.serviceNameKm,
                    rating: _rating,
                    commentKm: text,
                  );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('សូមអរគុណសម្រាប់ការវាយតម្លៃ!')),
              );
            },
          ),
        ],
      ),
    );
  }
}
