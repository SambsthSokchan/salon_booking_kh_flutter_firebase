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
  String _query = '';

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  String _roleLabel(UserRole role) {
    return switch (role) {
      UserRole.customer => 'អតិថិជន',
      UserRole.owner => 'ម្ចាស់ហាង',
      UserRole.admin => 'Admin',
    };
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final users = ref.watch(appDataProvider).users.where((u) {
      if (_roleFilter != null && u.role != _roleFilter) return false;
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('អ្នកប្រើប្រាស់', style: AppTypography.headlineLarge),
                  const SizedBox(height: 2),
                  Text(
                    'គ្រប់គ្រងអតិថិជន និងម្ចាស់ហាង',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'ស្វែងរកតាមឈ្មោះ ឬលេខទូរស័ព្ទ...',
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
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        borderSide: const BorderSide(color: AppColors.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppColors.radiusPill),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _UserFilterPill(
                          label: 'ទាំងអស់',
                          selected: _roleFilter == null,
                          onTap: () => setState(() => _roleFilter = null),
                        ),
                        const SizedBox(width: 8),
                        _UserFilterPill(
                          label: 'អតិថិជន',
                          selected: _roleFilter == UserRole.customer,
                          onTap: () =>
                              setState(() => _roleFilter = UserRole.customer),
                        ),
                        const SizedBox(width: 8),
                        _UserFilterPill(
                          label: 'ម្ចាស់ហាង',
                          selected: _roleFilter == UserRole.owner,
                          onTap: () =>
                              setState(() => _roleFilter = UserRole.owner),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final u = users[i];
                  final isOwner = u.role == UserRole.owner;
                  return Material(
                    color: AppColors.surfaceContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppColors.radiusCard),
                      side: const BorderSide(color: AppColors.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/admin/users/${u.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primarySoft,
                              child: Text(
                                _initials(u.name),
                                style: AppTypography.labelMedium.copyWith(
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
                                  Text(u.name, style: AppTypography.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    u.phone.isNotEmpty ? u.phone : u.email,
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
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isOwner
                                    ? AppColors.primarySoft
                                    : AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  AppColors.radiusPill,
                                ),
                                border: Border.all(
                                  color: isOwner
                                      ? AppColors.primarySoft
                                      : AppColors.outline,
                                ),
                              ),
                              child: Text(
                                _roleLabel(u.role),
                                style: AppTypography.labelSmall.copyWith(
                                  color: isOwner
                                      ? AppColors.onPrimarySoft
                                      : AppColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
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
      ),
    );
  }
}

class _UserFilterPill extends StatelessWidget {
  const _UserFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        side: BorderSide(
          color: selected ? AppColors.primarySoft : AppColors.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.onPrimarySoft : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
