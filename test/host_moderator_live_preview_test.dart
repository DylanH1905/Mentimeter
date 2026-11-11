import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentimeter/features/host_controller/domain/entities/live_entity.dart';
import 'package:mentimeter/features/host_controller/presentation/widgets/host_moderator_live_preview.dart';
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
    Future<void> pumpPreview(bool isAcceptingAnswers) => tester.pumpWidget(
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
  });
}
