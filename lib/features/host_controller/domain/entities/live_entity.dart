import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/data/models/qna_question_model.dart';

class LiveParticipant {
  const LiveParticipant({
    required this.id,
    required this.nickname,
    this.avatarUrl,
    this.score = 0,
  });

  final String id;
  final String nickname;
  final String? avatarUrl;
  final int score;
}

class LiveChatMessage {
  const LiveChatMessage({required this.name, required this.content});
  final String name;
  final String content;
}

class LiveEntity {
  final String id;
  final String title;
  final bool isActive;
  final String? pin;
  final String status;
  final bool isAcceptingAnswers;
  final SlideModel? currentSlide;
  final List<LiveParticipant> participants;
  final String slidesSnapshotJson;
  final List<LiveChatMessage> messages;
  final List<String> wordCloudWords;
  final List<int> optionCounts;
  final List<QnaQuestionModel> qnaQuestions;

  const LiveEntity({
    required this.id,
    required this.title,
    this.isActive = false,
    this.pin,
    this.status = 'Waiting',
    this.isAcceptingAnswers = true,
    this.currentSlide,
    this.participants = const [],
    this.slidesSnapshotJson = '[]',
    this.messages = const [],
    this.wordCloudWords = const [],
    this.optionCounts = const [],
    this.qnaQuestions = const [],
  });
}
