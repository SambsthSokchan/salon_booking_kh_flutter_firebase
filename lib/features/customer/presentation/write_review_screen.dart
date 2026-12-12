import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_pill_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  const WriteReviewScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  double _rating = 5;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(appDataProvider).bookings;
    final booking = bookings.where((b) => b.id == widget.bookingId).firstOrNull ??
        bookings.firstOrNull;
    if (booking == null) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppTopBar(title: 'សរសេរមតិវាយតម្លៃ'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'សរសេរមតិវាយតម្លៃ'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(booking.salonNameKm, style: AppTypography.titleLarge),
          Text(booking.serviceNameKm, style: AppTypography.bodySmall),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                Text('តើអ្នកពេញចិត្តកម្រិតណា?', style: AppTypography.titleMedium),
                const SizedBox(height: 10),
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
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _commentCtrl,
            label: 'មតិយោបល់របស់អ្នក',
            hintText: 'ចែករំលែកបទពិសោធន៍សេវាកម្មនៅហាងនេះ...',
            maxLines: 4,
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
            label: 'ផ្ញើមតិវាយតម្លៃ',
            onPressed: () {
              final text = _commentCtrl.text.trim().isEmpty
                  ? 'សេវាកម្មល្អ និងមានផាសុកភាព!'
                  : _commentCtrl.text.trim();
              ref.read(appDataProvider.notifier).addReview(
                    salonId: booking.salonId,
                    serviceNameKm: booking.serviceNameKm,
                    rating: _rating,
                    commentKm: text,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('សូមអរគុណសម្រាប់ការវាយតម្លៃ!')),
              );
              context.pop();
            },
          ),
        ),
      ),
    );
  }
}
