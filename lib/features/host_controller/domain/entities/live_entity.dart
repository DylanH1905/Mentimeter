class LiveEntity {
  final String id;
  final String title;
  final bool isActive;
  final String? pin;

  const LiveEntity({
    required this.id,
    required this.title,
    this.isActive = false,
    this.pin,
  });
}
