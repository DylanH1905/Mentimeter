class QnaQuestionModel {
  const QnaQuestionModel({
    required this.id,
    required this.content,
    required this.participantName,
    required this.votesCount,
    required this.isAnswered,
    required this.hasVoted,
    required this.createdAt,
  });

  final int id;
  final String content;
  final String participantName;
  final int votesCount;
  final bool isAnswered;
  final bool hasVoted;
  final DateTime createdAt;

  factory QnaQuestionModel.fromJson(Map<String, dynamic> json) =>
      QnaQuestionModel(
        id: (json['id'] ?? json['Id']) as int,
        content: (json['content'] ?? json['Content'] ?? '').toString(),
        participantName:
            (json['participantName'] ??
                    json['ParticipantName'] ??
                    'Participant')
                .toString(),
        votesCount:
            ((json['votesCount'] ?? json['VotesCount']) as num?)?.toInt() ?? 0,
        isAnswered:
            (json['isAnswered'] ?? json['IsAnswered']) as bool? ?? false,
        hasVoted: (json['hasVoted'] ?? json['HasVoted']) as bool? ?? false,
        createdAt: DateTime.parse(
          (json['createdAt'] ?? json['CreatedAt']).toString(),
        ),
      );
}
