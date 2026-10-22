import '../../domain/entities/live_entity.dart';
import '../../domain/repositories/live_repository.dart';
import '../api/live_api.dart';

class LiveRepositoryImpl implements LiveRepository {
  LiveRepositoryImpl(this.api);

  final LiveApi api;

  @override
  Future<LiveEntity> startSession(String presentationId) =>
      api.startSession(presentationId);

  @override
  Future<void> endSession(String presentationId, String sessionId) =>
      api.endSession(presentationId, sessionId);
}
