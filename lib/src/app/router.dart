import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/appointment/appointment_screen.dart';
import '../features/appointment/appointment_success_screen.dart';
import '../features/appointment/booking_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/doctor/doctor_detail_screen.dart';
import '../features/home/home_screen.dart';
import '../features/messages/chat_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/records/records_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/splash/splash_screen.dart';
import '../state/auth_provider.dart';

GoRouter createRouter(BuildContext context) {
  final authProvider = context.read<AuthProvider>();

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final publicRoutes = ['/', '/onboarding', '/login'];
      final isPublicRoute = publicRoutes.contains(state.matchedLocation);

      if (auth.status == AuthStatus.loading) {
        return null;
      }

      if (!auth.isAuthenticated && !isPublicRoute) {
        return '/login';
      }

      if (auth.isAuthenticated && isPublicRoute && state.matchedLocation != '/') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/search',
            builder: (_, __) => const SearchScreen(),
          ),
          GoRoute(
            path: '/appointments',
            builder: (_, __) => const AppointmentScreen(),
          ),
          GoRoute(
            path: '/records',
            builder: (_, __) => const RecordsScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (_, __) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/messages',
            builder: (_, __) => const MessagesScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/doctor/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return DoctorDetailScreen(doctorId: id);
        },
      ),
      GoRoute(
        path: '/booking-confirm',
        builder: (_, __) => const BookingConfirmScreen(),
      ),
      GoRoute(
        path: '/booking-success',
        builder: (_, __) => const AppointmentSuccessScreen(),
      ),
      GoRoute(
        path: '/chat/:doctorId',
        builder: (context, state) {
          final doctorId = state.pathParameters['doctorId'] ?? '';
          return ChatScreen(doctorId: doctorId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
