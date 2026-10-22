class PresentationEntity {
  final String id;
  final String name;
  final String description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool hasActiveSession;
  final String? activeSessionId;
  final String? activeSessionPin;

  const PresentationEntity({
    required this.id,
    required this.name,
    this.description = '',
    this.createdAt,
    this.updatedAt,
    this.hasActiveSession = false,
    this.activeSessionId,
    this.activeSessionPin,
  });
}
