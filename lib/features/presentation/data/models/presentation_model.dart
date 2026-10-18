import '../../domain/entities/presentation_entity.dart';

class PresentationModel extends PresentationEntity {
  const PresentationModel({
    required super.id,
    required super.name,
    super.description = '',
    super.createdAt,
    super.updatedAt,
  });

  factory PresentationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['Id'];
    final name = json['name'] ?? json['Name'];
    final description = json['description'] ?? json['Description'];
    final createdAt = json['createdAt'] ?? json['CreatedAt'];
    final updatedAt = json['updatedAt'] ?? json['UpdatedAt'];

    return PresentationModel(
      id: id.toString(),
      name: name as String? ?? 'Untitled presentation',
      description: description as String? ?? '',
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
      updatedAt: updatedAt is String ? DateTime.tryParse(updatedAt) : null,
    );
  }
}
