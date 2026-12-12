import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../customer/presentation/chat_with_salon_screen.dart';

class OwnerMessagesScreen extends ConsumerStatefulWidget {
  const OwnerMessagesScreen({super.key});

  @override
  ConsumerState<OwnerMessagesScreen> createState() =>
      _OwnerMessagesScreenState();
}

class _OwnerMessagesScreenState extends ConsumerState<OwnerMessagesScreen> {
  String _query = '';

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final allThreads = ref.watch(appDataProvider).chatThreads;
    final totalUnread =
        allThreads.fold<int>(0, (sum, t) => sum + t.unreadCount);
    final q = _query.trim().toLowerCase();
    final threads = q.isEmpty
        ? allThreads
        : allThreads
            .where(
              (t) =>
                  t.customerName.toLowerCase().contains(q) ||
                  t.lastMessage.toLowerCase().contains(q),
            )
            .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: 'សារ',
        actions: [
          if (totalUnread > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(AppColors.radiusPill),
              ),
              child: Text(
                '$totalUnread មិនទាន់អាន',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.onPrimarySoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ស្វែងរកសារអតិថិជន...',
                hintStyle: AppTypography.bodyMedium.copyWith(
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
          ),
          Expanded(
            child: threads.isEmpty
                ? Center(
                    child: Text(
                      'មិនទាន់មានការសន្ទនាទេ។',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: threads.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final t = threads[i];
                      final preview = t.lastMessage.isEmpty
                          ? 'ចាប់ផ្តើមសន្ទនា...'
                          : t.lastMessage;
                      return Material(
                        color: AppColors.surfaceContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusCard),
                          side: const BorderSide(color: AppColors.outline),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatWithSalonScreen(
                                  threadId: t.id,
                                  isOwnerView: true,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.primarySoft,
                                  child: Text(
                                    _initials(t.customerName),
                                    style: AppTypography.labelMedium.copyWith(
                                      color: AppColors.onPrimarySoft,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              t.customerName,
                                              style: AppTypography.titleMedium,
                                            ),
                                          ),
                                          if (t.lastMessageTime.isNotEmpty)
                                            Text(
                                              t.lastMessageTime,
                                              style: AppTypography.labelSmall
                                                  .copyWith(
                                                color: AppColors.onSurfaceMuted,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              preview,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                color: AppColors.onSurfaceMuted,
                                              ),
                                            ),
                                          ),
                                          if (t.unreadCount > 0) ...[
                                            const SizedBox(width: 8),
                                            CircleAvatar(
                                              radius: 9,
                                              backgroundColor:
                                                  AppColors.primary,
                                              child: Text(
                                                '${t.unreadCount}',
                                                style: AppTypography.labelSmall
                                                    .copyWith(
                                                  color: AppColors.onPrimary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
