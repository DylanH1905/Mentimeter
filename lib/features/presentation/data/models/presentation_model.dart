import '../../domain/entities/presentation_entity.dart';

class PresentationModel extends PresentationEntity {
  const PresentationModel({
    required super.id,
    required super.name,
    super.description = '',
  });

  factory PresentationModel.fromJson(Map<String, dynamic> json) {
    return PresentationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}
