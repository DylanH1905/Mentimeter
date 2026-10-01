import '../../domain/entities/report_entity.dart';

class ReportModel extends ReportEntity {
  const ReportModel({
    required super.id,
    required super.projectId,
    super.answerCounts = const {},
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      answerCounts: Map<String, int>.from(
        json['answerCounts'] as Map? ?? const {},
      ),
    );
  }
}
