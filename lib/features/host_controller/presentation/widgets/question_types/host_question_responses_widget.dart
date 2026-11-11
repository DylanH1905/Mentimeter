import 'package:flutter/material.dart';

import '../../../../presentation/data/models/slide_model.dart';
import '../../../domain/entities/live_entity.dart';
import 'host_multiple_choice_widget.dart';
import 'host_qna_widget.dart';
import 'host_word_cloud_widget.dart';
import '../host_ranking_widget.dart';
import '../host_luckydraw_widget.dart';

class HostQuestionResponsesWidget extends StatelessWidget {
  const HostQuestionResponsesWidget({
    super.key,
    required this.slide,
    required this.session,
    required this.onSetQnaAnswered,
    required this.showCorrectAnswers,
  });

  final SlideModel slide;
  final LiveEntity session;
  final void Function(int questionId, bool isAnswered) onSetQnaAnswered;
  final bool showCorrectAnswers;

  @override
  Widget build(BuildContext context) {
    if (slide.type == 'word_cloud') {
      return HostWordCloudWidget(words: session.wordCloudWords);
    }
    if (slide.type == 'open_ended') {
      return HostQnaWidget(
        questions: session.qnaQuestions,
        onSetAnswered: onSetQnaAnswered,
      );
    }
    if (slide.type == 'ranking') {
      return HostRankingWidget(participants: session.participants);
    }
    if (slide.type == 'luckydraw') {
      return HostLuckydrawWidget(participants: session.participants);
    }

    final options = slide.configuration['options'];
    if (options is! List) return const SizedBox.shrink();

    return HostMultipleChoiceWidget(
      options: options,
      optionImageUrls:
          slide.configuration['optionImageUrls'] as List? ?? const [],
      optionCounts: session.optionCounts,
      correctOptions: showCorrectAnswers
          ? (slide.configuration['correctOptions'] as List? ?? const [])
                .whereType<num>()
                .map((index) => index.toInt())
                .toList()
          : const [],
    );
  }
}
