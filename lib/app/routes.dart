import 'package:go_router/go_router.dart';
import 'package:mentimeter/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/login_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/register_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/reset_password_page.dart';
import 'package:mentimeter/features/home/presentation/pages/home_page.dart';
import 'package:mentimeter/features/participant/presentation/pages/join_session_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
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
  ],
);
