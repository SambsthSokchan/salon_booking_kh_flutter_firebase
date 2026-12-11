import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_user.dart';
import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class AdminManageUsersScreen extends ConsumerStatefulWidget {
  const AdminManageUsersScreen({super.key});

  @override
  ConsumerState<AdminManageUsersScreen> createState() =>
      _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState
    extends ConsumerState<AdminManageUsersScreen> {
  UserRole? _roleFilter;

  @override
  Widget build(BuildContext context, ) {
    final users = ref.watch(appDataProvider).users.where((u) {
      if (_roleFilter != null && u.role != _roleFilter) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text('គ្រប់គ្រងអ្នកប្រើប្រាស់',
                  style: AppTypography.headlineLarge),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('ទាំងអស់'),
                      selected: _roleFilter == null,
                      onSelected: (_) => setState(() => _roleFilter = null),
                    ),
                  ),
                  ...[
                    (UserRole.customer, 'អតិថិជន'),
                    (UserRole.owner, 'ម្ចាស់ហាង'),
                    (UserRole.admin, 'Admin'),
                  ].map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _roleFilter == item.$1,
                        onSelected: (_) =>
                            setState(() => _roleFilter = item.$1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final u = users[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius:
                          BorderRadius.circular(AppColors.radiusCard),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: ListTile(
                      onTap: () => context.push('/admin/users/${u.id}'),
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primarySoft,
                        child: Icon(Icons.person_rounded,
                            color: AppColors.onPrimarySoft),
                      ),
                      title: Text(u.name, style: AppTypography.titleMedium),
                      subtitle: Text('${u.phone} • ${u.role.name}',
                          style: AppTypography.bodySmall),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: u.isActive
                              ? AppColors.successSoft
                              : AppColors.errorSoft,
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusPill),
                        ),
                        child: Text(
                          u.isActive ? 'សកម្ម' : 'បានបិទ',
                          style: AppTypography.labelSmall.copyWith(
                            color: u.isActive
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
