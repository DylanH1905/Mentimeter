import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/login_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/register_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:mentimeter/features/home/presentation/pages/home_page.dart';
import 'package:mentimeter/features/profile/presentation/pages/profile_page.dart';
import 'package:mentimeter/features/participant/presentation/pages/join_session_page.dart';
import 'package:mentimeter/features/presentation/presentation/pages/presentation_dashboard_page.dart';
import 'package:mentimeter/features/presentation/presentation/pages/create_presentation_page.dart';
import 'package:mentimeter/features/presentation/presentation/pages/slide_builder_page.dart';
import 'package:mentimeter/features/host_controller/presentation/pages/host_session_controller_page.dart';
import 'package:mentimeter/features/participant/presentation/pages/participant_profile_setup_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(
    ref.read(authControllerProvider).isAuthenticated,
  );

  ref.listen(authControllerProvider, (previous, next) {
    authNotifier.value = next.isAuthenticated;
  });

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isLoggedIn = authNotifier.value;
      final location = state.matchedLocation;

      const guestOnlyRoutes = {
        '/login',
        '/register',
        '/forgot-password',
        '/reset-password',
      };

      final publicRoutes = {'/', '/join'};

      final isLiveRoute = location.startsWith('/live/');

      if (isLoggedIn && guestOnlyRoutes.contains(location)) {
        return '/';
      }

      if (!isLoggedIn && !guestOnlyRoutes.contains(location) && !publicRoutes.contains(location) && !isLiveRoute) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordPage(
          email: state.uri.queryParameters['email'] ?? '',
          token: state.uri.queryParameters['token'] ?? '',
        ),
      ),
      GoRoute(
        path: '/join',
        builder: (context, state) => const JoinSessionPage(),
      ),
      GoRoute(
        path: '/live/:pin',
        builder: (context, state) =>
            ParticipantProfileSetupPage(pin: state.pathParameters['pin'] ?? ''),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/presentations',
        builder: (context, state) => const PresentationDashboardPage(),
      ),
      GoRoute(
        path: '/presentations/new',
        builder: (context, state) => const CreatePresentationPage(),
      ),
      GoRoute(
        path: '/host/:presentationId/:sessionId',
        builder: (context, state) => HostSessionControllerPage(
          presentationId: state.pathParameters['presentationId']!,
          sessionId: state.pathParameters['sessionId'],
          presentationName: state.extra as String?,
        ),
      ),
      GoRoute(
        path: '/presentations/:presentationId/slides',
        builder: (context, state) => SlideBuilderPage(
          presentationId: state.pathParameters['presentationId'],
          presentationName: state.extra as String?,
        ),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authNotifier.dispose();
  });

  return router;
});
