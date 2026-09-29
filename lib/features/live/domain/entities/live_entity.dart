class LiveEntity {
  final String id;
  final String title;
  final bool isActive;

  const LiveEntity({
    required this.id,
    required this.title,
    this.isActive = false,
  });
}
