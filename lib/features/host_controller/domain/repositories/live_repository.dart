import '../entities/live_entity.dart';

abstract interface class LiveRepository {
  Future<LiveEntity> startSession(String title);
  Future<void> endSession(String id);
}
