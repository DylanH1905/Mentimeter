import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentimeter/features/presentation/presentation/providers/slide_builder_provider.dart';
import 'package:mentimeter/features/presentation/presentation/widgets/slide_builder/slide_builder_background_settings.dart';

void main() {
  testWidgets('selecting a background updates the active slide configuration', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: SlideBuilderBackgroundSettings()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('001'));
    await tester.pumpAndSettle();

    final builder = container.read(slideBuilderControllerProvider.notifier);
    expect(
      builder.currentSnapshot()['backgroundImage'],
      'assets/background/001.jpg',
    );

    await tester.tap(find.text('Default'));
    await tester.pumpAndSettle();
    expect(builder.currentSnapshot()['backgroundImage'], isNull);
  });
}
