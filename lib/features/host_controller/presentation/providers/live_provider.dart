import 'package:flutter/foundation.dart';

import '../../domain/entities/live_entity.dart';
import '../../domain/repositories/live_repository.dart';

class LiveProvider extends ChangeNotifier {
  LiveProvider(this.repository);

  final LiveRepository repository;

  LiveEntity? session;
  bool isLoading = false;
  String? error;

  Future<void> startSession(String title) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      session = await repository.startSession(title);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
