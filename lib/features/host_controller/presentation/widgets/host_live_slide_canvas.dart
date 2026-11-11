import 'package:flutter/material.dart';

import '../../../presentation/data/models/slide_model.dart';
import '../../../presentation/presentation/widgets/question_countdown.dart';
import '../../domain/entities/live_entity.dart';
import 'question_types/host_question_responses_widget.dart';

class HostLiveSlideCanvas extends StatelessWidget {
  const HostLiveSlideCanvas({
    super.key,
    required this.slide,
    required this.slideNumber,
    required this.slideCount,
    required this.session,
    required this.questionTimeSeconds,
    required this.onSetQnaAnswered,
  });

  final SlideModel slide;
  final int slideNumber;
  final int slideCount;
  final LiveEntity session;
  final int questionTimeSeconds;
  final void Function(int questionId, bool isAnswered) onSetQnaAnswered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = slide.type == 'open_ended'
        ? 'Q&A'
        : slide.type.replaceAll('_', ' ').toUpperCase();
    return Container(
      color: const Color(0xFF202D25),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 76),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
              decoration: BoxDecoration(
                color: const Color(0xFF29372E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Color(0xFFD8F078),
                          fontSize: 12,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        type,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '$slideNumber / $slideCount',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    slide.question,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (questionTimeSeconds > 0 && session.isAcceptingAnswers) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: QuestionCountdown(
                        key: ValueKey(slide.id),
                        durationInSeconds: questionTimeSeconds,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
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
      ),
    );
  }
}
