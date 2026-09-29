class ReportEntity {
  final String id;
  final String projectId;
  final Map<String, int> answerCounts;

  const ReportEntity({
    required this.id,
    required this.projectId,
    this.answerCounts = const {},
  });
}
