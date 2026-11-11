import 'package:flutter/material.dart';

import '../../../presentation/data/models/slide_model.dart';
import '../../domain/entities/live_entity.dart';
import 'host_live_chat_panel.dart';
import 'host_live_slide_canvas.dart';
import 'host_live_slide_navigation.dart';
import 'host_moderator_controls.dart';
import 'host_moderator_live_preview.dart';

class HostActiveSlideWidget extends StatelessWidget {
  const HostActiveSlideWidget({
    super.key,
    required this.slide,
    required this.slides,
    required this.session,
    required this.joinPin,
    required this.showChat,
    required this.startingQuestion,
    required this.ending,
    required this.isFullscreen,
    required this.correctAnswerRevealed,
    required this.onSelectSlide,
    required this.onStartQuestion,
    required this.onSetQnaAnswered,
    required this.onToggleChat,
    required this.onToggleFullscreen,
    required this.onEndSession,
    required this.onShowJoinCode,
    required this.onRevealCorrectAnswer,
  });

  final SlideModel slide;
  final List<SlideModel> slides;
  final LiveEntity session;
  final String? joinPin;
  final bool showChat;
  final bool startingQuestion;
  final bool ending;
  final bool isFullscreen;
  final bool correctAnswerRevealed;
  final ValueChanged<SlideModel> onSelectSlide;
  final VoidCallback onStartQuestion;
  final void Function(int questionId, bool isAnswered) onSetQnaAnswered;
  final VoidCallback onToggleChat;
  final VoidCallback onToggleFullscreen;
  final VoidCallback onEndSession;
  final VoidCallback onShowJoinCode;
  final VoidCallback onRevealCorrectAnswer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final currentIndex = slides.indexWhere((item) => item.id == slide.id);
      final questionTimeSeconds = slide.type == 'luckydraw'
          ? 0
          : (slide.configuration['questionTimeSeconds'] as num?)?.toInt() ?? 0;
      final canStartQuestion =
          questionTimeSeconds > 0 && !session.isAcceptingAnswers;
      final correctOptions = slide.configuration['correctOptions'];
      final canRevealCorrectAnswer =
          slide.type == 'multiple_choice' &&
          correctOptions is List &&
          correctOptions.isNotEmpty &&
          session.isAcceptingAnswers;
      return constraints.maxWidth < 760
          ? _moderatorView(
              currentIndex,
              canStartQuestion,
              canRevealCorrectAnswer,
            )
          : _presentationView(
              currentIndex,
              questionTimeSeconds,
              canStartQuestion,
              canRevealCorrectAnswer,
            );
    },
  );

  Widget _presentationView(
    int currentIndex,
    int questionTimeSeconds,
    bool canStartQuestion,
    bool canRevealCorrectAnswer,
  ) {
    final previousEnabled = currentIndex > 0;
    final nextEnabled = currentIndex >= 0 && currentIndex < slides.length - 1;
    return Stack(
      children: [
        Positioned.fill(
          child: HostLiveSlideCanvas(
            slide: slide,
            slideNumber: currentIndex < 0 ? 1 : currentIndex + 1,
            slideCount: slides.length,
            session: session,
            questionTimeSeconds: questionTimeSeconds,
            onSetQnaAnswered: onSetQnaAnswered,
            correctAnswerRevealed: correctAnswerRevealed,
          ),
        ),
        Positioned(
          left: 18,
          top: 16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton.filled(
                    tooltip: showChat ? 'Hide chat' : 'Show chat',
                    onPressed: onToggleChat,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xCC29372E),
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(
                      showChat ? Icons.chat_rounded : Icons.chat_outlined,
                    ),
                  ),
                  if (showChat) ...[
                    const SizedBox(height: 8),
                    HostLiveChatPanel(messages: session.messages),
                  ],
                ],
              ),
              if (joinPin != null && joinPin!.isNotEmpty) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onShowJoinCode,
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: const Text('Join code'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    backgroundColor: const Color(0xCC29372E),
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          top: 16,
          right: 18,
          child: Row(
            children: [
              IconButton.filled(
                tooltip: isFullscreen ? 'Exit fullscreen' : 'Enter fullscreen',
                onPressed: onToggleFullscreen,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCC29372E),
                  foregroundColor: Colors.white,
                ),
                icon: Icon(
                  isFullscreen
                      ? Icons.fullscreen_exit_rounded
                      : Icons.fullscreen_rounded,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: ending ? null : onEndSession,
                icon: ending
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.stop_circle_outlined),
                label: const Text('End session'),
              ),
            ],
          ),
        ),
        Positioned(
          left: 18,
          top: 0,
          bottom: 0,
          child: Center(
            child: HostLiveSlideNavigationButton(
              isNext: false,
              enabled: previousEnabled,
              onPressed: () => onSelectSlide(slides[currentIndex - 1]),
            ),
          ),
        ),
        Positioned(
          right: 18,
          top: 0,
          bottom: 0,
          child: Center(
            child: HostLiveSlideNavigationButton(
              isNext: true,
              enabled: nextEnabled,
              onPressed: () => onSelectSlide(slides[currentIndex + 1]),
            ),
          ),
        ),
        if (canStartQuestion)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: FilledButton.icon(
                onPressed: startingQuestion ? null : onStartQuestion,
                icon: startingQuestion
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow_rounded),
                label: const Text('Start question'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFD8F078),
                  foregroundColor: const Color(0xFF1C2820),
                ),
              ),
            ),
          ),
        if (canRevealCorrectAnswer)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: FilledButton.icon(
                onPressed: correctAnswerRevealed ? null : onRevealCorrectAnswer,
                icon: Icon(
                  correctAnswerRevealed
                      ? Icons.check_circle_outline_rounded
                      : Icons.visibility_rounded,
                ),
                label: Text(
                  correctAnswerRevealed
                      ? 'Answer revealed'
                      : 'Reveal correct answer',
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _moderatorView(
    int currentIndex,
    bool canStartQuestion,
    bool canRevealCorrectAnswer,
  ) => Stack(
    children: [
      const Positioned.fill(child: ColoredBox(color: Color(0xFF202D25))),
      Positioned.fill(
        child: HostModeratorControls(
          slides: slides,
          currentIndex: currentIndex,
          startingQuestion: startingQuestion,
          canStartQuestion: canStartQuestion,
          canRevealCorrectAnswer: canRevealCorrectAnswer,
          correctAnswerRevealed: correctAnswerRevealed,
          ending: ending,
          hasJoinCode: joinPin != null && joinPin!.isNotEmpty,
          expandedPreview:
              slide.type == 'open_ended' || slide.type == 'luckydraw',
          livePreview: HostModeratorLivePreview(
            slide: slide,
            slideNumber: currentIndex < 0 ? 1 : currentIndex + 1,
            slideCount: slides.length,
            session: session,
            onSetQnaAnswered: onSetQnaAnswered,
            correctAnswerRevealed: correctAnswerRevealed,
          ),
          onSelectSlide: onSelectSlide,
          onStartQuestion: onStartQuestion,
          onRevealCorrectAnswer: onRevealCorrectAnswer,
          onEndSession: onEndSession,
          onShowJoinCode: onShowJoinCode,
        ),
      ),
      Positioned(
        left: 12,
        bottom: 78,
        child: IconButton.filledTonal(
          tooltip: showChat ? 'Hide chat' : 'Show chat',
          onPressed: onToggleChat,
          style: IconButton.styleFrom(
            minimumSize: const Size(64, 64),
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF35483A),
          ),
          iconSize: 26,
          icon: Icon(showChat ? Icons.chat_rounded : Icons.chat_outlined),
        ),
      ),
      if (showChat)
        Positioned(
          left: 12,
          right: 12,
          bottom: 136,
          child: HostLiveChatPanel(
            messages: session.messages,
            width: double.infinity,
          ),
        ),
    ],
  );
}
