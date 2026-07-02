import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/home/presentation/screens/home_shell.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import 'app_routes.dart';

/// App router. A redirect guards every navigation against the current auth
/// status, and a [Listenable] re-runs the redirect whenever that status changes
/// (e.g. after login / logout / session restore).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider.select((s) => s.status), (_, _) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final location = state.matchedLocation;
      final onAuthScreen =
          location == AppRoutes.login || location == AppRoutes.signup;
      final onSplash = location == AppRoutes.splash;

      switch (status) {
        case AuthStatus.unknown:
          // Hold on splash until the session check resolves.
          return onSplash ? null : AppRoutes.splash;
        case AuthStatus.unauthenticated:
          return onAuthScreen ? null : AppRoutes.login;
        case AuthStatus.authenticated:
          return (onSplash || onAuthScreen) ? AppRoutes.home : null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, _) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const HomeShell(),
      ),
      GoRoute(
        path: AppRoutes.community,
        builder: (_, _) => const CommunityScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.chat}/:id',
        builder: (_, state) =>
            ChatScreen(conversationId: state.pathParameters['id']!),
      ),
    ],
  );
});
