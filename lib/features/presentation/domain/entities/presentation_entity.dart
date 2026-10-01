class PresentationEntity {
  final String id;
  final String name;
  final String description;

  const PresentationEntity({
    required this.id,
    required this.name,
    this.description = '',
  });
}
