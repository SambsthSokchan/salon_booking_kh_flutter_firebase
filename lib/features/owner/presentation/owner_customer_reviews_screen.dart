import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_top_bar.dart';

class OwnerCustomerReviewsScreen extends ConsumerStatefulWidget {
  const OwnerCustomerReviewsScreen({super.key});

  @override
  ConsumerState<OwnerCustomerReviewsScreen> createState() =>
      _OwnerCustomerReviewsScreenState();
}

class _OwnerCustomerReviewsScreenState
    extends ConsumerState<OwnerCustomerReviewsScreen> {
  String _filter = 'ទាំងអស់';

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'អ';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}';
    }
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }

  Future<void> _showReplyDialog(String reviewId) async {
    final ctrl = TextEditingController();
    final reply = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ឆ្លើយតបមតិអតិថិជន'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'សរសេរការឆ្លើយតប...',
          ),
          maxLines: 3,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          FilledButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) Navigator.pop(ctx, text);
            },
            child: const Text('ផ្ញើ'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (reply != null && mounted) {
      ref.read(appDataProvider.notifier).replyToReview(reviewId, reply);
    }
  }

  @override
  Widget build(BuildContext context) {
    final salon = ref.watch(ownerSalonProvider);
    final reviews = ref
        .watch(appDataProvider)
        .reviews
        .where((r) => r.salonId == salon.id)
        .toList();

    final unrepliedCount =
        reviews.where((r) => r.ownerReplyKm == null || r.ownerReplyKm!.isEmpty).length;
    final avgRating = reviews.isEmpty
        ? salon.rating
        : reviews.fold<double>(0, (s, r) => s + r.rating) / reviews.length;

    final filtered = switch (_filter) {
      'មិនទាន់ឆ្លើយតប' =>
        reviews.where((r) => r.ownerReplyKm == null || r.ownerReplyKm!.isEmpty).toList(),
      'ផ្កាយ 5' => reviews.where((r) => r.rating == 5).toList(),
      'ផ្កាយ 4 និងក្រោម' => reviews.where((r) => r.rating <= 4).toList(),
      _ => reviews,
    };

    final filters = [
      ('ទាំងអស់', 'ទាំងអស់'),
      ('មិនទាន់ឆ្លើយតប', 'មិនទាន់ឆ្លើយតប ($unrepliedCount)'),
      ('ផ្កាយ 5', 'ផ្កាយ 5'),
      ('ផ្កាយ 4 និងក្រោម', 'ផ្កាយ 4 និងក្រោម'),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'ការវាយតម្លៃអតិថិជន'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${avgRating.toStringAsFixed(1)} ★',
                        style: AppTypography.mono(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ផ្អែកលើការវាយតម្លៃ ${reviews.length}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  ),
                  child: Text(
                    '$unrepliedCount មិនទាន់ឆ្លើយតប',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.onPrimarySoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filters.map((f) {
              final selected = _filter == f.$1;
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
                  onTap: () => setState(() => _filter = f.$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      f.$2,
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
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppColors.radiusCard),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                'មិនទាន់មានការវាយតម្លៃនៅក្នុងផ្នែកនេះទេ។',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            )
          else
            ...filtered.map((r) {
              final hasReply =
                  r.ownerReplyKm != null && r.ownerReplyKm!.isNotEmpty;
              return Container(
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
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primarySoft,
                          child: Text(
                            _initials(r.customerName),
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.onPrimarySoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.customerName,
                                style: AppTypography.titleMedium,
                              ),
                              Text(
                                r.dateLabel,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < r.rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(r.commentKm, style: AppTypography.bodyMedium),
                    const SizedBox(height: 12),
                    if (hasReply)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusInput),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.onSurface,
                            ),
                            children: [
                              TextSpan(
                                text: 'ការឆ្លើយតបរបស់អ្នក:  ',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: r.ownerReplyKm),
                            ],
                          ),
                        ),
                      )
                    else
                      AppPillButton(
                        label: 'ឆ្លើយតប',
                        expanded: false,
                        onPressed: () => _showReplyDialog(r.id),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
