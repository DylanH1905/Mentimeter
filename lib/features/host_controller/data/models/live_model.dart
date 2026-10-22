import '../../domain/entities/live_entity.dart';

class LiveModel extends LiveEntity {
  const LiveModel({
    required super.id,
    required super.title,
    super.isActive = false,
  });

  factory LiveModel.fromJson(Map<String, dynamic> json) {
    return LiveModel(
      id: json['id'].toString(),
      title: json['title'] as String,
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
