import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../state/auth_provider.dart';
import '../features/splash/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/home/home_screen.dart';
import '../features/search/search_screen.dart';
import '../features/doctor/doctor_detail_screen.dart';
import '../features/appointment/appointment_screen.dart';
import '../features/appointment/booking_confirm_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/messages/chat_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_screen.dart';

GoRouter createRouter(BuildContext context) {
  final authProvider = context.read<AuthProvider>();

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final isLoggingIn =
          state.matchedLocation == '/login' || state.matchedLocation == '/';

      // Only the very first, un-started auth check should force the
      // splash route. Once initialize() has kicked off, `loading` can
      // also mean "signing in from the login screen" or "refreshing a
      // token in the background" – neither of those should yank the
      // user back to '/'.
      if (auth.status == AuthStatus.initial && state.matchedLocation != '/') {
        return '/';
      }

      if (auth.status == AuthStatus.loading) {
        return null;
      }

      if (!auth.isAuthenticated && !isLoggingIn) {
        return '/login';
      }

      if (auth.isAuthenticated && isLoggingIn) {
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
