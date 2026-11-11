import 'package:flutter/material.dart';

import '../../../../presentation/data/models/slide_model.dart';
import 'host_multiple_choice_widget.dart';
import 'host_word_cloud_widget.dart';

class HostQuestionResponsesWidget extends StatelessWidget {
  const HostQuestionResponsesWidget({
    super.key,
    required this.slide,
    required this.wordCloudWords,
  });

  final SlideModel slide;
  final List<String> wordCloudWords;

  @override
  Widget build(BuildContext context) {
    if (slide.type == 'word_cloud') {
      return HostWordCloudWidget(words: wordCloudWords);
    }

    final options = slide.configuration['options'];
    if (options is! List) return const SizedBox.shrink();

    return HostMultipleChoiceWidget(
      options: options,
      optionImageUrls:
          slide.configuration['optionImageUrls'] as List? ?? const [],
    );
  }
}
