import 'package:flutter/material.dart';
import 'package:mentimeter/app/routes.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  static const String appName = "Mentimeter";
  static const String version = "1.0.0";

  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [],
      child: MaterialApp.router(
        title: App.appName,
        routerConfig: appRouter,
      ),
    );
  }
}
