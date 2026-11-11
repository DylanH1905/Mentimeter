import '../../domain/entities/live_entity.dart';
import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/data/models/qna_question_model.dart';

import 'dart:convert';

class LiveModel extends LiveEntity {
  const LiveModel({
    required super.id,
    required super.title,
    super.isActive = false,
    super.pin,
    super.status,
    super.isAcceptingAnswers,
    super.currentSlide,
    super.participants,
    super.slidesSnapshotJson,
    super.messages,
    super.wordCloudWords,
    super.optionCounts,
    super.qnaQuestions,
  });

  factory LiveModel.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? json['Status'] ?? 'Waiting').toString();
    final rawSlides = json['slides'] ?? json['Slides'] ?? '[]';
    final slidesJson = rawSlides is String ? rawSlides : jsonEncode(rawSlides);
    final currentSlideJson = json['currentSlide'] ?? json['CurrentSlide'];
    SlideModel? currentSlide = currentSlideJson is Map<String, dynamic>
        ? SlideModel.fromJson(currentSlideJson)
        : null;
    if (currentSlide == null && status.toLowerCase() == 'active') {
      try {
        final slides = jsonDecode(slidesJson) as List;
        final decodedSlides = slides.whereType<Map<String, dynamic>>().toList()
          ..sort(
            (a, b) => ((a['order'] ?? a['Order'] ?? 0) as num).compareTo(
              (b['order'] ?? b['Order'] ?? 0) as num,
            ),
          );
        if (decodedSlides.isNotEmpty) {
          currentSlide = SlideModel.fromJson(decodedSlides.first);
        }
      } catch (_) {
        // Keep the active view available if older sessions contain invalid snapshots.
      }
    }
    return LiveModel(
      id: (json['id'] ?? json['Id']).toString(),
      title: json['title'] as String? ?? 'Live session',
      isActive: status.toLowerCase() == 'active',
      pin: (json['pin'] ?? json['Pin'])?.toString(),
      status: status,
      isAcceptingAnswers:
          (json['isAcceptingAnswers'] ?? json['IsAcceptingAnswers']) as bool? ??
          true,
      currentSlide: currentSlide,
      participants:
          ((json['participants'] ?? json['Participants']) as List? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(
                (participant) => LiveParticipant(
                  id: (participant['id'] ?? participant['Id']).toString(),
                  nickname:
                      (participant['nickname'] ??
                              participant['Nickname'] ??
                              'Participant')
                          .toString(),
                  avatarUrl:
                      (participant['avatarUrl'] ?? participant['AvatarUrl'])
                          ?.toString(),
                  score: ((participant['score'] ?? participant['Score']) as num?)
                          ?.toInt() ??
                      0,
                ),
              )
              .toList(),
      slidesSnapshotJson: slidesJson,
      messages: ((json['messages'] ?? json['Messages']) as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(
            (message) => LiveChatMessage(
              name: (message['name'] ?? message['Name'] ?? 'Participant')
                  .toString(),
              content: (message['content'] ?? message['Content'] ?? '')
                  .toString(),
            ),
          )
          .toList(),
      wordCloudWords:
          ((json['wordCloudWords'] ?? json['WordCloudWords']) as List? ??
                  const [])
              .map((word) => word.toString())
              .toList(),
      optionCounts:
          ((json['optionCounts'] ?? json['OptionCounts']) as List? ?? const [])
              .whereType<num>()
              .map((count) => count.toInt())
              .toList(),
      qnaQuestions:
          ((json['qnaQuestions'] ?? json['QnaQuestions']) as List? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(QnaQuestionModel.fromJson)
              .toList(),
    );
  }
}
