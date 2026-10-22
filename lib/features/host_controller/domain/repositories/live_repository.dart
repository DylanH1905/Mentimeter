import '../entities/live_entity.dart';

abstract interface class LiveRepository {
  Future<LiveEntity> startSession(String presentationId);
  Future<void> endSession(String presentationId, String sessionId);
}
