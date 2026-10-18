class PresentationEntity {
  final String id;
  final String name;
  final String description;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PresentationEntity({
    required this.id,
    required this.name,
    this.description = '',
    this.createdAt,
    this.updatedAt,
  });
}
