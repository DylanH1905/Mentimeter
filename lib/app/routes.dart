import 'package:go_router/go_router.dart';
import 'package:mentimeter/app/app.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const App(),
    ),
  ],
);