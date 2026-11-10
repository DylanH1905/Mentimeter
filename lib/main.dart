import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/app/app.dart';
import 'package:mentimeter/core/configs/environment.dart';

const _environment = String.fromEnvironment('ENV', defaultValue: 'dev');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Environment.instance.initialize(env: _environment);

  runApp(const ProviderScope(child: App()));
}