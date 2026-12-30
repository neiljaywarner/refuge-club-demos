// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golfclub_demo/main.dart';

void main() {
  testWidgets('GolfClubApp isolates state across remounts and avoids 2.0x overflow at 360px', (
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
        home: const TeeSheetPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final scrollable = find.byType(Scrollable);
    await tester.scrollUntilVisible(find.text('Full'), 200, scrollable: scrollable);
    await tester.pumpAndSettle();
    expect(find.text('Full'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('7:40 AM'), 200, scrollable: scrollable);
    await tester.scrollUntilVisible(find.text('7:50 AM'), 200, scrollable: scrollable);
    await tester.scrollUntilVisible(find.text('7:40 AM'), -200, scrollable: scrollable);
    await tester.pumpAndSettle();
    final signUpButton = find.descendant(
      of: find.ancestor(of: find.text('7:40 AM'), matching: find.byType(Card)),
      matching: find.text('Sign up'),
    );
    await tester.ensureVisible(signUpButton);
    await tester.pumpAndSettle();
    await tester.tap(signUpButton);
    await tester.pumpAndSettle();
    expect(find.text('Signed up'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const GolfClubApp());
    await tester.pumpAndSettle();
    expect(find.text('Signed up'), findsNothing);
  });
}
