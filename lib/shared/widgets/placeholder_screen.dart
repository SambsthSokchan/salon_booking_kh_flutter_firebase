import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_user.dart';
import '../../core/repositories/mock_salon_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_pill_button.dart';
import 'app_top_bar.dart';

class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.routePath,
  });

  final String title;
  final String routePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(title: title, showBack: context.canPop()),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 34,
                  color: AppColors.onPrimarySoft,
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: AppTypography.headlineMedium),
              const SizedBox(height: 6),
              Text(
                routePath,
                style: AppTypography.mono(
                  fontSize: 13,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 24),
                AppPillButton(
                  label: 'ប្តូរទៅអតិថិជន (Debug)',
                  variant: AppPillButtonVariant.soft,
                  onPressed: () {
                    ref
                        .read(appDataProvider.notifier)
                        .loginAsRole(UserRole.customer);
                    context.go('/customer/home');
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
