import 'package:flutter/foundation.dart';

import '../../domain/entities/live_entity.dart';
import '../../domain/repositories/live_repository.dart';

class LiveProvider extends ChangeNotifier {
  LiveProvider(this.repository);

  final LiveRepository repository;

  LiveEntity? session;
  bool isLoading = false;
  String? error;

  Future<void> startSession(String presentationId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      session = await repository.startSession(presentationId);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
