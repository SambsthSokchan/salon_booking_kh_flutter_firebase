import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../customer/presentation/chat_with_salon_screen.dart';

class OwnerMessagesScreen extends ConsumerWidget {
  const OwnerMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threads = ref.watch(appDataProvider).chatThreads;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar(title: 'សារពីអតិថិជន'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: threads.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final t = threads[i];
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppColors.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        ChatWithSalonScreen(threadId: t.id, isOwnerView: true),
                  ),
                );
              },
              leading: const CircleAvatar(
                backgroundColor: AppColors.primarySoft,
                child: Icon(Icons.person_rounded, color: AppColors.onPrimarySoft),
              ),
              title: Text(t.customerName, style: AppTypography.titleMedium),
              subtitle: Text(
                t.lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall,
              ),
              trailing: Text(t.lastMessageTime, style: AppTypography.labelSmall),
            ),
          );
        },
      ),
    );
  }
}
