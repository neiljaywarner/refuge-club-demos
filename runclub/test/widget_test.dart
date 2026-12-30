// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runclub_demo/main.dart';

void main() {
  testWidgets('RunClubApp isolates state across remounts and avoids 2.0x overflow at 360px', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: const SchedulePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final scrollable = find.byType(Scrollable);
    await tester.scrollUntilVisible(find.text('Easy (11:00+ /mi)'), 200, scrollable: scrollable);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'Easy, 11:00\+ /mi, 6 going')), findsOneWidget);

    await tester.tap(find.text("I'm in").first);
    await tester.pumpAndSettle();
    expect(find.text('Going'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'Easy, 11:00\+ /mi, 7 going')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const RunClubApp());
    await tester.pumpAndSettle();
    expect(find.text('Going'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'Easy, 11:00\+ /mi, 6 going')), findsOneWidget);
  });
}
