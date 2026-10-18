import '../../domain/entities/presentation_entity.dart';
import '../../domain/repositories/presentation_repository.dart';
import '../api/presentation_api.dart';

class PresentationRepositoryImpl implements PresentationRepository {
  PresentationRepositoryImpl(this.api);

  final PresentationApi api;

  @override
  Future<List<PresentationEntity>> getPresentations() async =>
      (await api.fetchPresentations()).cast<PresentationEntity>();

  @override
  Future<PresentationEntity> createPresentation(String name, String description) =>
      api.createPresentation(name, description);
}
