import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';
import '../api/project_api.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  ProjectRepositoryImpl(this.api);

  final ProjectApi api;

  @override
  Future<List<ProjectEntity>> getProjects() => api.fetchProjects();

  @override
  Future<ProjectEntity> createProject(String name, String description) =>
      api.createProject(name, description);
}
