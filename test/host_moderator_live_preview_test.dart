import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentimeter/features/host_controller/domain/entities/live_entity.dart';
import 'package:mentimeter/features/host_controller/presentation/widgets/host_live_slide_canvas.dart';
import 'package:mentimeter/features/host_controller/presentation/widgets/host_moderator_live_preview.dart';
import 'package:mentimeter/features/presentation/data/models/qna_question_model.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';

void main() {
  const slide = SlideModel(
    id: 1,
    order: 0,
    type: 'multiple_choice',
    question: 'Which answer is correct?',
    configuration: {
      'questionTimeSeconds': 20,
      'options': ['Choice A', 'Choice B'],
      'correctOptions': [0],
    },
  );

  testWidgets('hides multiple-choice content until the host starts it', (
    tester,
  ) async {
    Future<void> pumpPreview(
      bool isAcceptingAnswers, {
      bool correctAnswerRevealed = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 240,
            child: HostModeratorLivePreview(
              slide: slide,
              slideNumber: 1,
              slideCount: 1,
              session: LiveEntity(
                id: 'session',
                title: 'Presentation',
                isAcceptingAnswers: isAcceptingAnswers,
                optionCounts: const [3, 1],
              ),
              onSetQnaAnswered: (_, _) {},
              correctAnswerRevealed: correctAnswerRevealed,
            ),
          ),
        ),
      ),
    );

    await pumpPreview(false);
    expect(find.text('Question appears after you start it.'), findsOneWidget);
    expect(find.text(slide.question), findsNothing);
    expect(find.text('Choice A'), findsNothing);

    await pumpPreview(true);
    expect(find.text(slide.question), findsOneWidget);
    expect(find.text('Choice A'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await pumpPreview(true, correctAnswerRevealed: true);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('moderator mobile Q&A preview scrolls through questions', (
    tester,
  ) async {
    final questions = List.generate(
      12,
      (index) => QnaQuestionModel(
        id: index + 1,
        content: 'Question ${index + 1}',
        participantName: 'Participant ${index + 1}',
        votesCount: 0,
        isAnswered: false,
        hasVoted: false,
        createdAt: DateTime(2026, 1, index + 1),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 380,
              height: 240,
              child: HostModeratorLivePreview(
                slide: const SlideModel(
                  id: 2,
                  order: 1,
                  type: 'open_ended',
                  question: 'What would you like to ask?',
                  configuration: {},
                ),
                slideNumber: 2,
                slideCount: 2,
                session: LiveEntity(
                  id: 'session',
                  title: 'Presentation',
                  qnaQuestions: questions,
                ),
                onSetQnaAnswered: (_, _) {},
                correctAnswerRevealed: false,
              ),
            ),
          ),
        ),
      ),
    );

    final firstQuestion = find.text('Question 12');
    final topBeforeScroll = tester.getTopLeft(firstQuestion).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(firstQuestion).dy, lessThan(topBeforeScroll));
  });

  testWidgets('desktop slide canvas also hides a question before it starts', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 600,
            child: HostLiveSlideCanvas(
              slide: slide,
              slideNumber: 1,
              slideCount: 1,
              session: const LiveEntity(
                id: 'session',
                title: 'Presentation',
                isAcceptingAnswers: false,
              ),
              questionTimeSeconds: 20,
              onSetQnaAnswered: (_, _) {},
              correctAnswerRevealed: false,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Question appears after you start it.'), findsOneWidget);
    expect(find.text(slide.question), findsNothing);
    expect(find.text('Choice A'), findsNothing);
  });
}
