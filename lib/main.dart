import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/app/app.dart';
import 'package:mentimeter/core/configs/environment.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Environment.instance.initialize();

  runApp(const ProviderScope(child: App()));
}