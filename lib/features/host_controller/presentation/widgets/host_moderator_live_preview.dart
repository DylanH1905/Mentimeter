import 'package:flutter/material.dart';

import '../../../presentation/data/models/slide_model.dart';
import '../../domain/entities/live_entity.dart';
import 'question_types/host_question_responses_widget.dart';

class HostModeratorLivePreview extends StatelessWidget {
  const HostModeratorLivePreview({
    super.key,
    required this.slide,
    required this.slideNumber,
    required this.slideCount,
    required this.session,
    required this.onSetQnaAnswered,
    required this.correctAnswerRevealed,
  });

  final SlideModel slide;
  final int slideNumber;
  final int slideCount;
  final LiveEntity session;
  final void Function(int questionId, bool isAnswered) onSetQnaAnswered;
  final bool correctAnswerRevealed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final slideType = slide.type == 'open_ended'
        ? 'Q&A'
        : slide.type.replaceAll('_', ' ').toUpperCase();
    final questionTimeSeconds =
        (slide.configuration['questionTimeSeconds'] as num?)?.toInt() ?? 0;
    final backgroundImage = slide.configuration['backgroundImage'] as String?;
    final isWaitingForQuestionStart =
        slide.type == 'multiple_choice' &&
        questionTimeSeconds > 0 &&
        !session.isAcceptingAnswers;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF29372E),
        image: backgroundImage == null
            ? null
            : DecorationImage(
                image: AssetImage(backgroundImage),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: .4),
                  BlendMode.darken,
                ),
              ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD8F078),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isWaitingForQuestionStart ? 'WAITING TO START' : 'LIVE NOW',
                  style: TextStyle(
                    color: Color(0xFFD8F078),
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    slideType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$slideNumber / $slideCount',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (isWaitingForQuestionStart)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.hourglass_top_rounded,
                        color: Color(0xFFD8F078),
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Question appears after you start it.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                slide.question,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ClipRect(
                  child: SingleChildScrollView(
                    child: HostQuestionResponsesWidget(
                      slide: slide,
                      session: session,
                      onSetQnaAnswered: onSetQnaAnswered,
                      showCorrectAnswers: correctAnswerRevealed,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
