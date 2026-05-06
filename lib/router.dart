import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers/firebase_providers.dart';
import 'features/admin/presentation/admin_guard.dart';
import 'features/admin/presentation/admin_shell.dart';
import 'features/admin/presentation/bookings_admin_screen.dart';
import 'features/admin/presentation/dashboard_screen.dart';
import 'features/admin/presentation/notifications_admin_screen.dart';
import 'features/admin/presentation/services_admin_screen.dart';
import 'features/admin/presentation/settings_admin_screen.dart';
import 'features/admin/presentation/staff_admin_screen.dart';
import 'features/admin/presentation/users_admin_screen.dart';
import 'features/auth/presentation/forgot_password_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/phone_login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/booking/presentation/booking_flow_screen.dart';
import 'features/booking/presentation/booking_history_screen.dart';
import 'features/home/presentation/customer_shell.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/services/presentation/service_details_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  final isSignedIn = auth != null;

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot' ||
          location == '/phone' ||
          location == '/admin/login';
      if (!isSignedIn && !onAuthRoute) return '/login';
      if (isSignedIn && onAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/phone', builder: (_, __) => const PhoneLoginScreen()),
      GoRoute(path: '/admin/login', builder: (_, __) => const LoginScreen(isAdminIntent: true)),
      ShellRoute(
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/bookings', builder: (_, __) => const BookingHistoryScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: '/service/:id',
        builder: (_, state) => ServiceDetailsScreen(serviceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/book/:id',
        builder: (_, state) => BookingFlowScreen(serviceId: state.pathParameters['id']!),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminGuard(child: AdminShell(child: child)),
        routes: [
          GoRoute(path: '/admin', builder: (_, __) => const DashboardScreen()),
          GoRoute(path: '/admin/services', builder: (_, __) => const ServicesAdminScreen()),
          GoRoute(path: '/admin/bookings', builder: (_, __) => const BookingsAdminScreen()),
          GoRoute(path: '/admin/users', builder: (_, __) => const UsersAdminScreen()),
          GoRoute(path: '/admin/staff', builder: (_, __) => const StaffAdminScreen()),
          GoRoute(path: '/admin/notifications', builder: (_, __) => const NotificationsAdminScreen()),
          GoRoute(path: '/admin/settings', builder: (_, __) => const SettingsAdminScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text(state.error.toString())),
    ),
  );
});
