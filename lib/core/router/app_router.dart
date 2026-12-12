import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_banners_promos_screen.dart';
import '../../features/admin/presentation/admin_broadcast_announcements_screen.dart';
import '../../features/admin/presentation/admin_dispute_case_review_screen.dart';
import '../../features/admin/presentation/admin_manage_categories_screen.dart';
import '../../features/admin/presentation/admin_manage_salon_detail_screen.dart';
import '../../features/admin/presentation/admin_manage_salons_screen.dart';
import '../../features/admin/presentation/admin_manage_users_screen.dart';
import '../../features/admin/presentation/admin_platform_reports_screen.dart';
import '../../features/admin/presentation/admin_platform_settings_screen.dart';
import '../../features/admin/presentation/admin_salon_application_detail_screen.dart';
import '../../features/admin/presentation/admin_salon_approval_screen.dart';
import '../../features/admin/presentation/admin_user_detail_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/auth/presentation/splash_welcome_screen.dart';
import '../../features/auth/presentation/verify_otp_screen.dart';
import '../../features/customer/presentation/book_appointment_screen.dart';
import '../../features/customer/presentation/booking_confirmed_screen.dart';
import '../../features/customer/presentation/booking_details_screen.dart';
import '../../features/customer/presentation/chat_with_salon_screen.dart';
import '../../features/customer/presentation/customer_messages_screen.dart';
import '../../features/customer/presentation/edit_profile_screen.dart';
import '../../features/customer/presentation/explore_salons_screen.dart';
import '../../features/customer/presentation/favorite_salons_screen.dart';
import '../../features/customer/presentation/filter_sort_salons_screen.dart';
import '../../features/customer/presentation/help_support_screen.dart';
import '../../features/customer/presentation/home_screen.dart';
import '../../features/customer/presentation/loyalty_rewards_screen.dart';
import '../../features/customer/presentation/my_bookings_screen.dart';
import '../../features/customer/presentation/nearby_salons_map_screen.dart';
import '../../features/customer/presentation/notifications_screen.dart';
import '../../features/customer/presentation/payment_khqr_screen.dart';
import '../../features/customer/presentation/profile_screen.dart';
import '../../features/customer/presentation/promotions_vouchers_screen.dart';
import '../../features/customer/presentation/request_salon_screen.dart';
import '../../features/customer/presentation/reschedule_appointment_screen.dart';
import '../../features/customer/presentation/salon_detail_screen.dart';
import '../../features/customer/presentation/salon_portfolio_gallery_screen.dart';
import '../../features/customer/presentation/salon_reviews_screen.dart';
import '../../features/customer/presentation/submit_request_screen.dart';
import '../../features/customer/presentation/write_review_screen.dart';
import '../../features/owner/presentation/add_edit_service_screen.dart';
import '../../features/owner/presentation/manage_bookings_screen.dart';
import '../../features/owner/presentation/manage_services_screen.dart';
import '../../features/owner/presentation/owner_add_staff_member_screen.dart';
import '../../features/owner/presentation/owner_add_walkin_booking_screen.dart';
import '../../features/owner/presentation/owner_booking_detail_screen.dart';
import '../../features/owner/presentation/owner_create_promotion_screen.dart';
import '../../features/owner/presentation/owner_customer_directory_screen.dart';
import '../../features/owner/presentation/owner_customer_reviews_screen.dart';
import '../../features/owner/presentation/owner_dashboard_screen.dart';
import '../../features/owner/presentation/owner_edit_working_hours_screen.dart';
import '../../features/owner/presentation/owner_manage_gallery_screen.dart';
import '../../features/owner/presentation/owner_messages_screen.dart';
import '../../features/owner/presentation/owner_notifications_screen.dart';
import '../../features/owner/presentation/owner_payout_history_screen.dart';
import '../../features/owner/presentation/owner_payout_khqr_screen.dart';
import '../../features/owner/presentation/owner_revenue_analytics_screen.dart';
import '../../features/owner/presentation/owner_status_screen.dart';
import '../../features/owner/presentation/register_salon_screen.dart';
import '../../features/owner/presentation/salon_profile_settings_screen.dart';
import '../../features/owner/presentation/staff_daily_schedule_screen.dart';
import '../../shared/widgets/role_bottom_nav_bar.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../repositories/mock_salon_repository.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref
    ..listen(authStateProvider, (_, _) => refreshNotifier.value++)
    ..listen(currentUserRoleProvider, (_, _) => refreshNotifier.value++)
    ..listen(ownerSalonProvider, (_, _) => refreshNotifier.value++)
    ..onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final user = ref.read(authStateProvider);
      final role = ref.read(currentUserRoleProvider);
      final ownerSalon = ref.read(ownerSalonProvider);
      final loc = state.matchedLocation;
      const authRoutes = {
        '/splash',
        '/login',
        '/register',
        '/forgot-password',
        '/verify-otp',
        '/reset-password',
      };
      final isAuthRoute = authRoutes.contains(loc);

      if (user == null && !isAuthRoute) {
        return '/login';
      }

      if (user != null) {
        if (!AppConfig.useMockData &&
            (loc == '/splash' || loc == '/login' || loc == '/register')) {
          return switch (role) {
            UserRole.customer => '/customer/home',
            UserRole.owner => '/owner/dashboard',
            UserRole.admin => '/admin/approvals',
          };
        }
        if (role == UserRole.owner &&
            loc.startsWith('/owner') &&
            loc != '/owner/status' &&
            loc != '/owner/register' &&
            ownerSalon.status != SalonApprovalStatus.approved) {
          return '/owner/status';
        }
        if (loc.startsWith('/owner') &&
            loc != '/owner/register' &&
            role != UserRole.owner) {
          return role == UserRole.admin ? '/admin/approvals' : '/customer/home';
        }
        if (loc.startsWith('/admin') && role != UserRole.admin) {
          return role == UserRole.owner ? '/owner/dashboard' : '/customer/home';
        }
      }
      return null;
    },
    routes: [
      // --- Auth & Onboarding (6) ---
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashWelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (_, _) => const VerifyOtpScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),

      // --- Customer Shell (4 tabs + subroutes = 26 screens) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: RoleBottomNavBar(
              role: UserRole.customer,
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/home',
                builder: (_, _) => const CustomerHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/explore',
                builder: (_, _) => const ExploreSalonsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/bookings',
                builder: (_, _) => const MyBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Customer standalone routes (static before :id)
      GoRoute(
        path: '/customer/map',
        builder: (_, _) => const NearbySalonsMapScreen(),
      ),
      GoRoute(
        path: '/customer/filter',
        builder: (_, _) => const FilterSortSalonsScreen(),
      ),
      GoRoute(
        path: '/customer/payment-khqr',
        builder: (_, _) => const PaymentKhqrScreen(),
      ),
      GoRoute(
        path: '/customer/booking-confirmed',
        builder: (_, _) => const BookingConfirmedScreen(),
      ),
      GoRoute(
        path: '/customer/favorites',
        builder: (_, _) => const FavoriteSalonsScreen(),
      ),
      GoRoute(
        path: '/customer/vouchers',
        builder: (_, _) => const PromotionsVouchersScreen(),
      ),
      GoRoute(
        path: '/customer/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/customer/loyalty',
        builder: (_, _) => const LoyaltyRewardsScreen(),
      ),
      GoRoute(
        path: '/customer/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/customer/messages',
        builder: (_, _) => const CustomerMessagesScreen(),
      ),
      GoRoute(
        path: '/customer/messages/:threadId',
        builder: (_, state) => ChatWithSalonScreen(
          threadId: state.pathParameters['threadId']!,
        ),
      ),
      GoRoute(
        path: '/customer/help',
        builder: (_, _) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/customer/request-salon',
        builder: (_, _) => const RequestSalonScreen(),
      ),
      GoRoute(
        path: '/customer/support-ticket',
        builder: (_, _) => const SubmitRequestScreen(),
      ),
      GoRoute(
        path: '/customer/salon/:id',
        builder: (_, state) => SalonDetailScreen(
          salonId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customer/salon/:id/gallery',
        builder: (_, state) => SalonPortfolioGalleryScreen(
          salonId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customer/salon/:id/reviews',
        builder: (_, state) => SalonReviewsScreen(
          salonId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customer/book/:salonId',
        builder: (_, state) => BookAppointmentScreen(
          salonId: state.pathParameters['salonId']!,
        ),
      ),
      GoRoute(
        path: '/customer/bookings/:id',
        builder: (_, state) => BookingDetailsScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customer/bookings/:id/reschedule',
        builder: (_, state) => RescheduleAppointmentScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customer/bookings/:id/review',
        builder: (_, state) => WriteReviewScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),

      // --- Owner Shell (4 tabs + subroutes = 20 screens + /owner/status) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: RoleBottomNavBar(
              role: UserRole.owner,
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/owner/dashboard',
                builder: (_, _) => const OwnerDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/owner/bookings',
                builder: (_, _) => const ManageBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/owner/services',
                builder: (_, _) => const ManageServicesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/owner/settings',
                builder: (_, _) => const SalonProfileSettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Owner standalone routes (static BEFORE :id!)
      GoRoute(
        path: '/owner/status',
        builder: (_, _) => const OwnerStatusScreen(),
      ),
      GoRoute(
        path: '/owner/register',
        builder: (_, _) => const RegisterSalonScreen(),
      ),
      GoRoute(
        path: '/owner/bookings/walk-in',
        builder: (_, _) => const OwnerAddWalkinBookingScreen(),
      ),
      GoRoute(
        path: '/owner/bookings/:id',
        builder: (_, state) => OwnerBookingDetailScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/owner/schedule',
        builder: (_, _) => const StaffDailyScheduleScreen(),
      ),
      GoRoute(
        path: '/owner/messages',
        builder: (_, _) => const OwnerMessagesScreen(),
      ),
      GoRoute(
        path: '/owner/notifications',
        builder: (_, _) => const OwnerNotificationsScreen(),
      ),
      GoRoute(
        path: '/owner/services/edit',
        builder: (_, state) => AddEditServiceScreen(
          serviceId: state.uri.queryParameters['serviceId'],
        ),
      ),
      GoRoute(
        path: '/owner/settings/hours',
        builder: (_, _) => const OwnerEditWorkingHoursScreen(),
      ),
      GoRoute(
        path: '/owner/settings/staff',
        builder: (_, _) => const OwnerAddStaffMemberScreen(),
      ),
      GoRoute(
        path: '/owner/settings/gallery',
        builder: (_, _) => const OwnerManageGalleryScreen(),
      ),
      GoRoute(
        path: '/owner/analytics',
        builder: (_, _) => const OwnerRevenueAnalyticsScreen(),
      ),
      GoRoute(
        path: '/owner/payout-khqr',
        builder: (_, _) => const OwnerPayoutKhqrScreen(),
      ),
      GoRoute(
        path: '/owner/payout-history',
        builder: (_, _) => const OwnerPayoutHistoryScreen(),
      ),
      GoRoute(
        path: '/owner/promotions/create',
        builder: (_, _) => const OwnerCreatePromotionScreen(),
      ),
      GoRoute(
        path: '/owner/reviews',
        builder: (_, _) => const OwnerCustomerReviewsScreen(),
      ),
      GoRoute(
        path: '/owner/customers',
        builder: (_, _) => const OwnerCustomerDirectoryScreen(),
      ),

      // --- Admin Shell (4 tabs + subroutes = 12 screens) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: RoleBottomNavBar(
              role: UserRole.admin,
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/approvals',
                builder: (_, _) => const AdminSalonApprovalScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/salons',
                builder: (_, _) => const AdminManageSalonsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/users',
                builder: (_, _) => const AdminManageUsersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/reports',
                builder: (_, _) => const AdminPlatformReportsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin/approvals/:id',
        builder: (_, state) => AdminSalonApplicationDetailScreen(
          salonId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/admin/salons/:id',
        builder: (_, state) => AdminManageSalonDetailScreen(
          salonId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/admin/users/:id',
        builder: (_, state) => AdminUserDetailScreen(
          userId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/admin/disputes/:id',
        builder: (_, state) => AdminDisputeCaseReviewScreen(
          disputeId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/admin/categories',
        builder: (_, _) => const AdminManageCategoriesScreen(),
      ),
      GoRoute(
        path: '/admin/banners',
        builder: (_, _) => const AdminBannersPromosScreen(),
      ),
      GoRoute(
        path: '/admin/announcements',
        builder: (_, _) => const AdminBroadcastAnnouncementsScreen(),
      ),
      GoRoute(
        path: '/admin/settings',
        builder: (_, _) => const AdminPlatformSettingsScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
