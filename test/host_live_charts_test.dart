import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentimeter/features/host_controller/domain/entities/live_entity.dart';
import 'package:mentimeter/features/host_controller/presentation/widgets/host_ranking_widget.dart';
import 'package:mentimeter/features/host_controller/presentation/widgets/question_types/host_multiple_choice_widget.dart';

void main() {
  testWidgets('multiple-choice results show counts and mark correct options', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HostMultipleChoiceWidget(
              options: ['First', 'Second'],
              optionImageUrls: [],
              optionCounts: [4, 2],
              correctOptions: [1],
            ),
          ),
        ),
      ),
    );

    expect(find.text('4 (67%)'), findsOneWidget);
    expect(find.text('2 (33%)'), findsOneWidget);
    expect(find.text('6 votes'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('ranking chart orders participants from highest score down', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HostRankingWidget(
              participants: [
                LiveParticipant(id: '1', nickname: 'Low', score: 2),
                LiveParticipant(id: '2', nickname: 'High', score: 8),
                LiveParticipant(id: '3', nickname: 'Middle', score: 5),
              ],
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('High')).dy,
      lessThan(tester.getTopLeft(find.text('Middle')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Middle')).dy,
      lessThan(tester.getTopLeft(find.text('Low')).dy),
    );
  });
}
