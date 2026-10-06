import 'package:go_router/go_router.dart';
import 'package:mentimeter/app/app.dart';
import 'package:mentimeter/features/authentication/presentation/pages/login_page.dart';
import 'package:mentimeter/features/authentication/presentation/pages/register_page.dart';

final appRouter = GoRouter(
  initialLocation: '/register',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/register'),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
  ],
);
