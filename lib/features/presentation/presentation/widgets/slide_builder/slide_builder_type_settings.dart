import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import 'multiple_choice_question_widget.dart';
import 'open_ended_question_widget.dart';
import 'rating_scale_question_widget.dart';
import 'word_cloud_question_widget.dart';

class SlideBuilderTypeSettings extends ConsumerWidget {
  const SlideBuilderTypeSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    return switch (builder.type) {
      SlideType.multipleChoice => MultipleChoiceQuestionWidget(
          options: builder.options,
          allowMultiple: builder.allowMultiple,
          onChanged: builder.refresh,
          onAllowMultipleChanged: (value) {
            builder.allowMultiple = value;
            builder.refresh();
          },
          onAddOption: () {
            builder.options.add(TextEditingController());
            builder.refresh();
          },
          onRemoveOption: (index) {
            builder.options.removeAt(index).dispose();
            builder.refresh();
          },
        ),
      SlideType.wordCloud => WordCloudQuestionWidget(
          maxResponses: builder.maxWordResponses,
          onMaxResponsesChanged: (value) {
            builder.maxWordResponses = value ?? 3;
            builder.refresh();
          },
        ),
      SlideType.scale => RatingScaleQuestionWidget(
          minimum: builder.scaleMin,
          maximum: builder.scaleMax,
          style: builder.scaleStyle,
          showLabels: builder.showLabels,
          onMinimumChanged: (value) {
            builder.scaleMin = value;
            if (builder.scaleMax <= value) builder.scaleMax = value + 1;
            builder.refresh();
          },
          onMaximumChanged: (value) {
            builder.scaleMax = value;
            if (builder.scaleMin >= value) builder.scaleMin = value - 1;
            builder.refresh();
          },
          onStyleChanged: (value) {
            builder.scaleStyle = value ?? 'Numbers';
            builder.refresh();
          },
          onShowLabelsChanged: (value) {
            builder.showLabels = value;
            builder.refresh();
          },
        ),
      SlideType.openEnded => OpenEndedQuestionWidget(
          answerLength: builder.answerLength,
          onAnswerLengthChanged: (value) {
            builder.answerLength = value ?? builder.answerLength;
            builder.refresh();
          },
        ),
    };
  }
}
