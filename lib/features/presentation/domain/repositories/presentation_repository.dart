import '../entities/presentation_entity.dart';

abstract interface class PresentationRepository {
  Future<List<PresentationEntity>> getPresentations();
  Future<PresentationEntity> createPresentation(String name, String description);
}
