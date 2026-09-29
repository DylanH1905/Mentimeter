class ProjectEntity {
  final String id;
  final String name;
  final String description;

  const ProjectEntity({
    required this.id,
    required this.name,
    this.description = '',
  });
}
