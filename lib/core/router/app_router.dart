import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:safety_checkin/core/di/firebase_providers.dart';
import 'package:safety_checkin/features/auth/presentation/login_screen.dart';
import 'package:safety_checkin/features/auth/presentation/register_screen.dart';
import 'package:safety_checkin/features/checkin/presentation/home_screen.dart';
import 'package:safety_checkin/features/profile/presentation/profile_screen.dart';
import 'package:safety_checkin/features/contacts/presentation/contacts_screen.dart';
import 'package:safety_checkin/features/contacts/presentation/add_edit_contact_screen.dart';
import 'package:safety_checkin/features/settings/presentation/settings_screen.dart';
import 'package:safety_checkin/features/checkin/presentation/checkin_history_screen.dart';

part 'app_router.g.dart';

/// Router configuration cho ứng dụng
@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authStateChanges = ref.watch(authStateChangesProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final user = authStateChanges.value;
      final isLoggedIn = user != null;
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      // Nếu chưa đăng nhập và không ở màn hình login/register → redirect về login
      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      // Nếu đã đăng nhập và đang ở màn hình login/register → redirect về home
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }

      return null; // Không redirect
    },
    refreshListenable: GoRouterRefreshStream(authStateChanges),
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Main routes (cần đăng nhập)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/contacts',
        name: 'contacts',
        builder: (context, state) => const ContactsScreen(),
      ),
      GoRoute(
        path: '/contacts/add',
        name: 'addContact',
        builder: (context, state) => const AddEditContactScreen(),
      ),
      GoRoute(
        path: '/contacts/edit/:id',
        name: 'editContact',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AddEditContactScreen(contactId: id);
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/checkin-history',
        name: 'checkinHistory',
        builder: (context, state) => const CheckinHistoryScreen(),
      ),
    ],
  );
}

/// Helper class để refresh GoRouter khi auth state thay đổi
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
