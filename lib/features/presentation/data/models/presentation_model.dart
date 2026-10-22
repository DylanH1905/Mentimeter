import '../../domain/entities/presentation_entity.dart';

class PresentationModel extends PresentationEntity {
  const PresentationModel({
    required super.id,
    required super.name,
    super.description = '',
    super.createdAt,
    super.updatedAt,
    super.hasActiveSession,
    super.activeSessionId,
    super.activeSessionPin,
  });

  factory PresentationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['Id'];
    final name = json['name'] ?? json['Name'];
    final description = json['description'] ?? json['Description'];
    final createdAt = json['createdAt'] ?? json['CreatedAt'];
    final updatedAt = json['updatedAt'] ?? json['UpdatedAt'];
    final hasActiveSession = json['hasActiveSession'] ?? json['HasActiveSession'];
    final activeSessionId = json['activeSessionId'] ?? json['ActiveSessionId'];
    final activeSessionPin = json['activeSessionPin'] ?? json['ActiveSessionPin'];

    return PresentationModel(
      id: id.toString(),
      name: name as String? ?? 'Untitled presentation',
      description: description as String? ?? '',
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
      updatedAt: updatedAt is String ? DateTime.tryParse(updatedAt) : null,
      hasActiveSession: hasActiveSession as bool? ?? false,
      activeSessionId: activeSessionId?.toString(),
      activeSessionPin: activeSessionPin?.toString(),
    );
  }
}
