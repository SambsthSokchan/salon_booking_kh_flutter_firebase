import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class CustomerMessagesScreen extends ConsumerStatefulWidget {
  const CustomerMessagesScreen({super.key});

  @override
  ConsumerState<CustomerMessagesScreen> createState() =>
      _CustomerMessagesScreenState();
}

class _CustomerMessagesScreenState
    extends ConsumerState<CustomerMessagesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
                  t.salonNameKm.toLowerCase().contains(q) ||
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
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'ស្វែងរកការសន្ទនាជាមួយហាង...',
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
                          onTap: () =>
                              context.push('/customer/messages/${t.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primarySoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.storefront_outlined,
                                    color: AppColors.onPrimarySoft,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              t.salonNameKm,
                                              style: AppTypography.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (t.lastMessageTime.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              t.lastMessageTime,
                                              style: AppTypography.labelSmall
                                                  .copyWith(
                                                color: AppColors.onSurfaceMuted,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              preview,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                color: AppColors.onSurfaceMuted,
                                              ),
                                            ),
                                          ),
                                          if (t.unreadCount > 0) ...[
                                            const SizedBox(width: 10),
                                            CircleAvatar(
                                              radius: 10,
                                              backgroundColor:
                                                  AppColors.primary,
                                              child: Text(
                                                '${t.unreadCount}',
                                                style: AppTypography.labelSmall
                                                    .copyWith(
                                                  color: AppColors.onPrimary,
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
