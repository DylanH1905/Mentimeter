import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentimeter/features/reports_analytics/presentation/widgets/report_bar_chart.dart';

void main() {
  testWidgets('renders and repaints a centered frequency word cloud', (
    tester,
  ) async {
    var words = const ['focus', 'focus', 'team', 'ideas'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: ReportWordCloud(words: words),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsOneWidget);

    words = const ['team', 'team', 'team', 'focus', 'ideas'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 600,
              child: ReportWordCloud(words: words),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
