import 'package:flutter/foundation.dart';

import '../../domain/entities/presentation_entity.dart';
import '../../domain/repositories/presentation_repository.dart';

class PresentationProvider extends ChangeNotifier {
  PresentationProvider(this.repository);

  final PresentationRepository repository;

  List<PresentationEntity> presentations = const [];
  bool isLoading = false;
  String? error;

  Future<void> loadPresentations() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      presentations = await repository.getPresentations();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
