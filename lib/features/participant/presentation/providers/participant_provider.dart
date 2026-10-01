import 'package:flutter/foundation.dart';

import '../../domain/entities/participant_entity.dart';
import '../../domain/repositories/participant_repository.dart';

class ParticipantProvider extends ChangeNotifier {
  ParticipantProvider(this.repository);

  final ParticipantRepository repository;

  ParticipantEntity? currentParticipant;
  bool isLoading = false;
  String? error;

  Future<void> joinSession(String pin, String nickname, String avatar) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      currentParticipant = await repository.joinSession(pin, nickname, avatar);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
