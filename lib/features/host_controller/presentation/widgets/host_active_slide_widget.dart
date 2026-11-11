import 'package:flutter/material.dart';

import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/presentation/widgets/question_countdown.dart';
import '../../domain/entities/live_entity.dart';
import 'host_participant_list_widget.dart';
import 'question_types/host_question_responses_widget.dart';

class HostActiveSlideWidget extends StatelessWidget {
  const HostActiveSlideWidget({
    super.key,
    required this.slide,
    required this.slides,
    required this.session,
    required this.showChat,
    required this.startingQuestion,
    required this.onSelectSlide,
    required this.onStartQuestion,
    required this.onSetQnaAnswered,
  });

  final SlideModel slide;
  final List<SlideModel> slides;
  final LiveEntity session;
  final bool showChat;
  final bool startingQuestion;
  final ValueChanged<SlideModel> onSelectSlide;
  final VoidCallback onStartQuestion;
  final void Function(int questionId, bool isAnswered) onSetQnaAnswered;

  @override
  Widget build(BuildContext context) {
    if (_hasQuestionTimer(slide) && !session.isAcceptingAnswers) {
      return _questionLobby(context);
    }
    return _activeSlide(context);
  }

  bool _hasQuestionTimer(SlideModel slide) =>
      ((slide.configuration['questionTimeSeconds'] as num?)?.toInt() ?? 0) > 0;

  Widget _activeSlide(BuildContext context) {
    final theme = Theme.of(context);
    final currentIndex = slides.indexWhere((item) => item.id == slide.id);
    final questionTimeSeconds =
        (slide.configuration['questionTimeSeconds'] as int?) ?? 0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _slideNavigation(theme, currentIndex),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 12,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'LIVE',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const Spacer(),
                                  Text(
                                    slide.type == 'open_ended'
                                        ? 'Q&A'
                                        : slide.type
                                              .replaceAll('_', ' ')
                                              .toUpperCase(),
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 42),
                              Text(
                                slide.question,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineLarge,
                              ),
                              if (questionTimeSeconds > 0) ...[
                                const SizedBox(height: 20),
                                Center(
                                  child: QuestionCountdown(
                                    key: ValueKey(slide.id),
                                    durationInSeconds: questionTimeSeconds,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 32),
                              HostQuestionResponsesWidget(
                                slide: slide,
                                session: session,
                                onSetQnaAnswered: onSetQnaAnswered,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (showChat) ...[
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 280,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Chat', style: theme.textTheme.titleLarge),
                                const Divider(),
                                Expanded(
                                  child: session.messages.isEmpty
                                      ? const Center(
                                          child: Text('No messages yet.'),
                                        )
                                      : ListView(
                                          children: session.messages
                                              .map(
                                                (message) => ListTile(
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  title: Text(message.name),
                                                  subtitle: Text(
                                                    message.content,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _questionLobby(BuildContext context) {
    final theme = Theme.of(context);
    final currentIndex = slides.indexWhere((item) => item.id == slide.id);
    final attendees = HostParticipantListWidget(
      participants: session.participants,
    );
    final waitingCard = Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.hourglass_top_rounded,
                size: 52,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Waiting to start',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${session.participants.length} participants are in the lobby',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: startingQuestion ? null : onStartQuestion,
                icon: startingQuestion
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow_rounded),
                label: const Text('Start question'),
              ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _slideNavigation(theme, currentIndex),
                  const SizedBox(height: 12),
                  Expanded(
                    child: compact
                        ? ListView(
                            children: [
                              SizedBox(height: 260, child: waitingCard),
                              const SizedBox(height: 12),
                              attendees,
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(flex: 3, child: waitingCard),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: SingleChildScrollView(child: attendees),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _slideNavigation(ThemeData theme, int currentIndex) => Column(
    children: [
      Row(
        children: [
          Text(
            'Slide ${currentIndex < 0 ? 1 : currentIndex + 1} of ${slides.length}',
            style: theme.textTheme.titleMedium,
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Previous slide',
            onPressed: currentIndex > 0
                ? () => onSelectSlide(slides[currentIndex - 1])
                : null,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          IconButton(
            tooltip: 'Next slide',
            onPressed: currentIndex >= 0 && currentIndex < slides.length - 1
                ? () => onSelectSlide(slides[currentIndex + 1])
                : null,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
      if (slides.isNotEmpty) ...[
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: slides.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => ChoiceChip(
              label: Text('Slide ${index + 1}'),
              selected: slides[index].id == slide.id,
              onSelected: (_) => onSelectSlide(slides[index]),
            ),
          ),
        ),
      ],
    ],
  );
}
