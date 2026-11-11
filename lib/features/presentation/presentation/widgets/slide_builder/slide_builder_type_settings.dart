import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';

import 'multiple_choice_question_widget.dart';
import 'multiple_choice_config.dart';
import 'rating_scale_question_widget.dart';
import 'slide_builder_fields.dart';
import 'word_cloud_question_widget.dart';

class SlideBuilderTypeSettings extends ConsumerWidget {
  const SlideBuilderTypeSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(slideBuilderControllerProvider);
    final builder = ref.read(slideBuilderControllerProvider.notifier);
    const timerOptions = <int>[0, 15, 30, 45, 60, 90, 120, 180, 300];
    final questionSettings = switch (builder.type) {
      SlideType.multipleChoice => MultipleChoiceQuestionWidget(
        key: ValueKey(builder.currentSlide),
        config: MultipleChoiceConfig(
          options: builder.options,
          optionImageUrls: builder.optionImageUrls,
          correctOptions: builder.correctOptions,
          points: builder.points,
          allowMultiple: builder.allowMultiple,
          awardSpeedBonus: builder.awardSpeedBonus,
          onChanged: builder.edit,
          onOptionImageChanged: (index, url) {
            builder.optionImageUrls[index] = url;
            builder.edit();
          },
          onCorrectOptionChanged: (index) {
            if (builder.allowMultiple) {
              if (builder.correctOptions.contains(index)) {
                builder.correctOptions.remove(index);
              } else {
                builder.correctOptions.add(index);
              }
            } else {
              builder.correctOptions = [index];
            }
            builder.edit();
          },
          onPointsChanged: (value) {
            builder.points = value;
            builder.edit();
          },
          onAllowMultipleChanged: (value) {
            builder.allowMultiple = value;
            if (!value && builder.correctOptions.length > 1) {
              builder.correctOptions = [builder.correctOptions.first];
            }
            builder.edit();
          },
          onAwardSpeedBonusChanged: (value) {
            builder.awardSpeedBonus = value;
            builder.edit();
          },
          onAddOption: () {
            builder.options.add(TextEditingController());
            builder.optionImageUrls.add('');
            builder.edit();
          },
          onRemoveOption: (index) {
            builder.correctOptions = builder.correctOptions
                .where((correctIndex) => correctIndex != index)
                .map(
                  (correctIndex) =>
                      correctIndex > index ? correctIndex - 1 : correctIndex,
                )
                .toList();
            builder.options.removeAt(index).dispose();
            builder.optionImageUrls.removeAt(index);
            builder.edit();
          },
        ),
      ),
      SlideType.wordCloud => WordCloudQuestionWidget(
        maxResponses: builder.maxWordResponses,
        onMaxResponsesChanged: (value) {
          builder.maxWordResponses = value ?? 3;
          builder.edit();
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
          builder.edit();
        },
        onMaximumChanged: (value) {
          builder.scaleMax = value;
          if (builder.scaleMin >= value) builder.scaleMin = value - 1;
          builder.edit();
        },
        onStyleChanged: (value) {
          builder.scaleStyle = value ?? 'Numbers';
          builder.edit();
        },
        onShowLabelsChanged: (value) {
          builder.showLabels = value;
          builder.edit();
        },
      ),
      SlideType.openEnded => const _QnaQuestionSettings(),
      SlideType.ranking => const _RankingQuestionSettings(),
      SlideType.luckydraw => const _LuckydrawSettings(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (builder.type != SlideType.luckydraw) ...[
          const SlideBuilderFieldLabel('QUESTION TIMER'),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: builder.questionTimeSeconds,
            decoration: InputDecoration(
              filled: true,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            items: [
              for (final seconds in timerOptions)
                DropdownMenuItem(
                  value: seconds,
                  child: Text(seconds == 0 ? 'No timer' : '$seconds seconds'),
                ),
            ],
            onChanged: (seconds) {
              if (seconds == null) return;
              builder.questionTimeSeconds = seconds;
              builder.edit();
            },
          ),
          const SizedBox(height: 20),
        ],
        questionSettings,
      ],
    );
  }
}

class _RankingQuestionSettings extends StatelessWidget {
  const _RankingQuestionSettings();

  @override
  Widget build(BuildContext context) => Text(
    'Scores are calculated from correct answers on scored questions before this slide.',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 13,
      height: 1.45,
    ),
  );
}

class _QnaQuestionSettings extends StatelessWidget {
  const _QnaQuestionSettings();

  @override
  Widget build(BuildContext context) => Text(
    'Participants can ask questions and vote for questions from the audience.',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 13,
      height: 1.45,
    ),
  );
}

class _LuckydrawSettings extends StatelessWidget {
  const _LuckydrawSettings();

  @override
  Widget build(BuildContext context) => Text(
    'The host can draw one random winner from everyone in the live session.',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 13,
      height: 1.45,
    ),
  );
}
