// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golfclub_demo/main.dart';
import 'package:golfclub_demo/refuge_bridge_footer.dart';

void main() {
  group('TeeSheetPage Part of Refuge footer (#2)', () {
    testWidgets(
      'renders honest Live vs Soon footer on 400px mobile without overflow and opens Refuge links',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final openedLinks = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            home: TeeSheetPage(
              onOpenUrl: (url) {
                openedLinks.add(url);
                return true;
              },
            ),
          ),
        );

        final footer = find.byKey(const ValueKey('refuge_bridge_footer'));
        await tester.scrollUntilVisible(footer, 300);
        await tester.pumpAndSettle();

        expect(footer, findsOneWidget);
        expect(
          find.textContaining(
            'This is one feature of Refuge, a home for clubs, ministries and groups.',
          ),
          findsOneWidget,
        );
        expect(find.text('In this demo:'), findsOneWidget);
        expect(
          find.text('Weekly tee-time sheet (four players per tee time).'),
          findsOneWidget,
        );
        expect(find.text('Soon:'), findsOneWidget);
        expect(find.text('Messages/DMs, events, group video.'), findsOneWidget);
        expect(find.textContaining(r'$49'), findsNothing);

        final demoLink = find.byKey(
          const ValueKey('bridge_community_demo_link'),
        );
        await tester.ensureVisible(demoLink);
        await tester.tap(demoLink);
        await tester.pumpAndSettle();

        final aboutLink = find.byKey(
          const ValueKey('bridge_about_refuge_link'),
        );
        await tester.ensureVisible(aboutLink);
        await tester.tap(aboutLink);
        await tester.pumpAndSettle();

        expect(openedLinks, [
          RefugeBridgeFooter.communityDemoUrl,
          RefugeBridgeFooter.aboutRefugeUrl,
        ]);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders cleanly on desktop width (1280px) without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: TeeSheetPage(onOpenUrl: (_) => true)),
      );

      final footer = find.byKey(const ValueKey('refuge_bridge_footer'));
      await tester.scrollUntilVisible(footer, 300);
      await tester.pumpAndSettle();

      expect(footer, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
