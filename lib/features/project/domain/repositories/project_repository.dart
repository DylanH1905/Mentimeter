import '../entities/project_entity.dart';

abstract interface class ProjectRepository {
  Future<List<ProjectEntity>> getProjects();
  Future<ProjectEntity> createProject(String name, String description);
}
