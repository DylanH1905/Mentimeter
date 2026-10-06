import 'package:flutter/material.dart';
import 'package:mentimeter/app/routes.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class App extends StatelessWidget {
  static const String appName = "Mentimeter";
  static const String version = "1.0.0";

  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: App.appName,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.paper,
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      routerConfig: appRouter,
    );
  }
}
