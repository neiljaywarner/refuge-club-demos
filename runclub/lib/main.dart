// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'calendar_actions_stub.dart'
    if (dart.library.js_interop) 'calendar_actions_web.dart'
    as calendar_actions;
import 'refuge_bridge_footer.dart';
import 'run_calendar.dart';

void main() => runApp(const RunClubApp());

enum _CalendarChoice { google, ics }

class RunClubApp extends StatelessWidget {
  const RunClubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Lakeside Run Club (demo)',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFFE4572E),
      useMaterial3: true,
    ),
    home: const SchedulePage(),
  );
}

class PaceGroup {
  PaceGroup(this.name, this.pace, this.going);
  final String name;
  final String pace;
  int going;
}

class GroupRun {
  GroupRun(
    this.day,
    this.time,
    this.title,
    this.place,
    this.distance,
    this.groups,
  );
  final String day, time, title, place, distance;
  final List<PaceGroup> groups;
}

// Fake data only.
final runs = <GroupRun>[
  GroupRun(
    'Tuesday',
    '6:00 AM',
    'Track Tuesday',
    'High school track',
    '4-5 mi',
    [
      PaceGroup('Easy', '11:00+ /mi', 6),
      PaceGroup('Steady', '9:30 /mi', 9),
      PaceGroup('Fast', '8:00 /mi', 4),
    ],
  ),
  GroupRun('Thursday', '6:00 PM', 'Social Run', 'Lakeside Coffee', '3 mi', [
    PaceGroup('Walk/Run', '13:00+ /mi', 5),
    PaceGroup('Easy', '11:00 /mi', 11),
    PaceGroup('Steady', '9:30 /mi', 7),
  ]),
  GroupRun(
    'Saturday',
    '7:00 AM',
    'Long Run',
    'Trailhead parking lot',
    '6-12 mi',
    [
      PaceGroup('Easy', '11:00+ /mi', 8),
      PaceGroup('Steady', '9:30 /mi', 12),
      PaceGroup('Fast', '8:00 /mi', 6),
    ],
  ),
];

class SchedulePage extends StatefulWidget {
  const SchedulePage({
    super.key,
    this.now,
    this.onOpenGoogleCalendar,
    this.onDownloadIcs,
    this.onOpenUrl,
  });

  final DateTime Function()? now;
  final bool Function(String url)? onOpenGoogleCalendar;
  final bool Function({required String filename, required String icsContent})?
  onDownloadIcs;
  final bool Function(String url)? onOpenUrl;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final Map<GroupRun, PaceGroup> _mine = {};

  void _rsvp(GroupRun run, PaceGroup g) => setState(() {
    final prev = _mine[run];
    if (prev != null) prev.going--;
    if (prev == g) {
      _mine.remove(run);
    } else {
      g.going++;
      _mine[run] = g;
    }
  });

  void _handleCalendarChoice(GroupRun run, _CalendarChoice choice) {
    final nowUtc = (widget.now ?? DateTime.now)().toUtc();
    final event = buildRunCalendarEvent(
      day: run.day,
      time: run.time,
      title: run.title,
      place: run.place,
      distance: run.distance,
      nowUtc: nowUtc,
    );
    switch (choice) {
      case _CalendarChoice.google:
        final url = buildGoogleCalendarUrl(event).toString();
        (widget.onOpenGoogleCalendar ?? calendar_actions.openExternalUrl)(url);
      case _CalendarChoice.ics:
        final ics = buildRunIcs(event, dtStampUtc: nowUtc);
        (widget.onDownloadIcs ?? calendar_actions.downloadIcsFile)(
          filename: event.filename,
          icsContent: ics,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lakeside Run Club'),
        backgroundColor: cs.primaryContainer,
      ),
      body: ListView(
        padding: const .all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 12),
          Text(
            'This week\'s group runs',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text(
            'Pick your pace group and tap "I\'m in" so the leader knows who to wait for.',
          ),
          const SizedBox(height: 12),
          for (final run in runs)
            Card(
              child: Padding(
                padding: const .all(16),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                '${run.day} ${run.time}: ${run.title}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text('${run.place} · ${run.distance}'),
                            ],
                          ),
                        ),
                        PopupMenuButton<_CalendarChoice>(
                          key: ValueKey('add_to_calendar_${run.title}'),
                          tooltip: 'Add to calendar',
                          icon: const Icon(Icons.event_available),
                          onSelected: (choice) =>
                              _handleCalendarChoice(run, choice),
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: _CalendarChoice.google,
                              child: ListTile(
                                dense: true,
                                contentPadding: .zero,
                                leading: Icon(Icons.open_in_new),
                                title: Text('Google Calendar'),
                              ),
                            ),
                            PopupMenuItem(
                              value: _CalendarChoice.ics,
                              child: ListTile(
                                dense: true,
                                contentPadding: .zero,
                                leading: Icon(Icons.download),
                                title: Text('Download .ics file'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final g in run.groups)
                      ListTile(
                        contentPadding: .zero,
                        leading: const Icon(Icons.directions_run),
                        title: Text('${g.name} (${g.pace})'),
                        subtitle: Text('${g.going} going'),
                        trailing: _mine[run] == g
                            ? FilledButton.icon(
                                onPressed: () => _rsvp(run, g),
                                icon: const Icon(Icons.check),
                                label: const Text('Going'),
                              )
                            : OutlinedButton(
                                onPressed: () => _rsvp(run, g),
                                child: const Text("I'm in"),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          RefugeBridgeFooter(
            inThisDemo:
                'Weekly group runs, pace-group RSVPs, and calendar export.',
            privacyNote:
                'RSVPs stay on this screen only. Exporting to Google Calendar opens Google with event details; .ics downloads a file to your device.',
            onOpenUrl: widget.onOpenUrl ?? calendar_actions.openExternalUrl,
          ),
        ],
      ),
    );
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const .all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3C4),
      borderRadius: .circular(8),
    ),
    child: const Text(
      'Demo, fake data. Lakeside Run Club is made up, and RSVPs stay on this screen only.',
      style: TextStyle(fontWeight: .bold),
    ),
  );
}
