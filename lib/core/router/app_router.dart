import 'dart:async';

import 'package:chat_app/core/providers/firebase_providers.dart';
import 'package:chat_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:chat_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:chat_app/features/auth/presentation/screens/verification_screen.dart';
import 'package:chat_app/features/auth/presentation/screens/welcome_screen.dart';
import 'package:chat_app/features/chat/presentation/screens/message_screen.dart';
import 'package:chat_app/features/directory/presentation/screens/search_screen.dart';
import 'package:chat_app/features/home/presentation/screens/home_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _loggedOutRoutes = {'/welcome', '/sign-in', '/sign-up'};

/// Bridges a Firebase auth stream into a [Listenable] so GoRouter re-runs
/// its redirect logic whenever the sign-in state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<void> _subscription;

  GoRouterRefreshStream(Stream<void> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(firebaseAuthProvider);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: GoRouterRefreshStream(auth.authStateChanges()),
    redirect: (context, state) {
      final loggedIn = auth.currentUser != null;
      final loggingIn = _loggedOutRoutes.contains(state.matchedLocation);

      if (!loggedIn) return loggingIn ? null : '/welcome';
      if (loggedIn && loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/verify',
        builder: (context, state) =>
            VerificationScreen(email: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeShellScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) =>
            MessageScreen(args: state.extra as MessageScreenArgs),
      ),
    ],
  );
});
