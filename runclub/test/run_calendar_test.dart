import 'dart:convert';

// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runclub_demo/main.dart';
import 'package:runclub_demo/refuge_bridge_footer.dart';
import 'package:runclub_demo/run_calendar.dart';

void main() {
  group('America/Chicago DST & next-occurrence math', () {
    test('handles winter CST (UTC-6) and summer CDT (UTC-5)', () {
      // Winter CST: Tuesday Jan 13, 2026 06:00 CT == 12:00 UTC.
      expect(
        chicagoLocalToUtc(year: 2026, month: 1, day: 13, hour: 6, minute: 0),
        DateTime.utc(2026, 1, 13, 12, 0),
      );
      // Summer CDT: Tuesday Jul 7, 2026 06:00 CT == 11:00 UTC.
      expect(
        chicagoLocalToUtc(year: 2026, month: 7, day: 7, hour: 6, minute: 0),
        DateTime.utc(2026, 7, 7, 11, 0),
      );
    });

    test(
      'handles exact US Central spring-forward and fall-back boundaries',
      () {
        // 2026 DST starts Sun Mar 8 at 02:00 CST (08:00 UTC).
        expect(isChicagoDaylightTime(DateTime.utc(2026, 3, 8, 7, 59)), isFalse);
        expect(isChicagoDaylightTime(DateTime.utc(2026, 3, 8, 8, 0)), isTrue);
        // 2026 DST ends Sun Nov 1 at 02:00 CDT (07:00 UTC).
        expect(isChicagoDaylightTime(DateTime.utc(2026, 11, 1, 6, 59)), isTrue);
        expect(isChicagoDaylightTime(DateTime.utc(2026, 11, 1, 7, 0)), isFalse);
      },
    );

    test(
      'preserves CT wall-clock hour when rolling 7 days across spring-forward',
      () {
        final next = nextChicagoOccurrenceUtc(
          weekday: DateTime.saturday,
          hour: 7,
          minute: 0,
          nowUtc: DateTime.utc(2026, 3, 7, 14, 0),
        );
        expect(next, DateTime.utc(2026, 3, 14, 12, 0));
      },
    );

    test(
      'preserves CT wall-clock hour when rolling 7 days across fall-back',
      () {
        final next = nextChicagoOccurrenceUtc(
          weekday: DateTime.saturday,
          hour: 7,
          minute: 0,
          nowUtc: DateTime.utc(2026, 10, 31, 13, 0),
        );
        expect(next, DateTime.utc(2026, 11, 7, 13, 0));
      },
    );

    test(
      'returns same day when run is still ahead and rolls +7 days at exact start',
      () {
        expect(
          nextChicagoOccurrenceUtc(
            weekday: DateTime.thursday,
            hour: 18,
            minute: 0,
            nowUtc: DateTime.utc(2026, 7, 9, 22, 30),
          ),
          DateTime.utc(2026, 7, 9, 23, 0),
        );
        expect(
          nextChicagoOccurrenceUtc(
            weekday: DateTime.thursday,
            hour: 18,
            minute: 0,
            nowUtc: DateTime.utc(2026, 7, 9, 23, 0),
          ),
          DateTime.utc(2026, 7, 16, 23, 0),
        );
      },
    );

    test('parses 12-hour times including noon and midnight', () {
      expect(parseTwelveHourTime('6:00 AM'), (6, 0));
      expect(parseTwelveHourTime('6:00 PM'), (18, 0));
      expect(parseTwelveHourTime('12:00 AM'), (0, 0));
      expect(parseTwelveHourTime('12:30 PM'), (12, 30));
      expect(() => parseTwelveHourTime('25:00 PM'), throwsFormatException);
    });
  });

  group('RFC 5545 .ics generation & Google Calendar template URL', () {
    test('escapes backslashes, semicolons, commas, and newlines', () {
      expect(
        escapeIcsText('Track, Field; Lane \\1\nBring water\r\nSee you there'),
        r'Track\, Field\; Lane \\1\nBring water\nSee you there',
      );
    });

    test('folds lines longer than 75 UTF-8 octets with CRLF + space', () {
      final longLine = 'DESCRIPTION:${'a' * 120}';
      final folded = foldIcsLine(longLine);
      final physicalLines = folded.split('\r\n');
      expect(physicalLines.length, greaterThan(1));
      for (final segment in physicalLines) {
        expect(utf8.encode(segment).length, lessThanOrEqualTo(75));
      }
      expect(physicalLines.skip(1), everyElement(startsWith(' ')));
    });

    test('builds valid 60-minute .ics event and Google Calendar URL', () {
      final now = DateTime.utc(2026, 7, 6, 15, 0); // Monday in CDT
      final event = buildRunCalendarEvent(
        day: 'Tuesday',
        time: '6:00 AM',
        title: 'Track Tuesday',
        place: 'High school track, North gate; Lot B',
        distance: '4-5 mi',
        nowUtc: now,
      );

      expect(event.title, 'Track Tuesday (Lakeside Run Club demo)');
      expect(event.startUtc, DateTime.utc(2026, 7, 7, 11, 0));
      expect(event.endUtc, DateTime.utc(2026, 7, 7, 12, 0));
      expect(event.description, contains('Refuge demo'));
      expect(event.description, contains('made-up data'));

      final ics = buildRunIcs(event, dtStampUtc: now);
      expect(ics, startsWith('BEGIN:VCALENDAR\r\n'));
      expect(ics, endsWith('END:VCALENDAR\r\n'));
      expect(ics, contains('DTSTART:20260707T110000Z\r\n'));
      expect(ics, contains('DTEND:20260707T120000Z\r\n'));
      expect(ics, contains(r'LOCATION:High school track\, North gate\; Lot B'));
      expect(ics, contains('SUMMARY:Track Tuesday (Lakeside Run Club demo)'));

      final googleUrl = buildGoogleCalendarUrl(event);
      expect(googleUrl.host, 'calendar.google.com');
      expect(googleUrl.path, '/calendar/render');
      expect(googleUrl.queryParameters['action'], 'TEMPLATE');
      expect(
        googleUrl.queryParameters['text'],
        'Track Tuesday (Lakeside Run Club demo)',
      );
      expect(
        googleUrl.queryParameters['dates'],
        '20260707T110000Z/20260707T120000Z',
      );
      expect(googleUrl.queryParameters['ctz'], 'America/Chicago');
      expect(
        googleUrl.queryParameters['location'],
        'High school track, North gate; Lot B',
      );
    });
  });

  group('SchedulePage Add to calendar & Part of Refuge footer UI', () {
    testWidgets(
      'each run card exposes Google Calendar and .ics actions while keeping DemoBanner copy',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final openedUrls = <String>[];
        final downloadedFiles = <(String filename, String content)>[];

        await tester.pumpWidget(
          MaterialApp(
            home: SchedulePage(
              now: () => DateTime.utc(2026, 7, 6, 15, 0),
              onOpenGoogleCalendar: (url) {
                openedUrls.add(url);
                return true;
              },
              onDownloadIcs: ({required filename, required icsContent}) {
                downloadedFiles.add((filename, icsContent));
                return true;
              },
            ),
          ),
        );

        expect(
          find.text(
            'Demo, fake data. Lakeside Run Club is made up, and RSVPs stay on this screen only.',
          ),
          findsOneWidget,
        );
        expect(find.byTooltip('Add to calendar'), findsNWidgets(runs.length));

        await tester.tap(
          find.byKey(const ValueKey('add_to_calendar_Track Tuesday')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Google Calendar'));
        await tester.pumpAndSettle();

        expect(openedUrls, hasLength(1));
        expect(
          openedUrls.single,
          contains('calendar.google.com/calendar/render'),
        );
        expect(openedUrls.single, contains('ctz=America%2FChicago'));

        await tester.tap(
          find.byKey(const ValueKey('add_to_calendar_Track Tuesday')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Download .ics file'));
        await tester.pumpAndSettle();

        expect(downloadedFiles, hasLength(1));
        expect(downloadedFiles.single.$1, 'lakeside-track-tuesday.ics');
        expect(downloadedFiles.single.$2, contains('BEGIN:VEVENT'));
        expect(
          downloadedFiles.single.$2,
          contains('SUMMARY:Track Tuesday (Lakeside Run Club demo)'),
        );
      },
    );

    testWidgets(
      'renders Part of Refuge footer on 400px mobile without overflow, honest Soon copy, and calendar privacy note (#2, #7)',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final openedLinks = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            home: SchedulePage(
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
        expect(find.text('Soon:'), findsOneWidget);
        expect(find.text('Messages/DMs, events, group video.'), findsOneWidget);
        expect(
          find.textContaining('RSVPs stay on this screen only.'),
          findsAtLeastNWidgets(1),
        );
        expect(
          find.textContaining('Exporting to Google Calendar opens Google'),
          findsOneWidget,
        );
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
  });
}
