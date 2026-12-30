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
  final String day;
  final String time;
  final String title;
  final String place;
  final String distance;
  final List<PaceGroup> groups;
}

/// Returns a fresh mutable list of sample group runs for each mounted screen.
List<GroupRun> buildInitialRuns() => [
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

/// Fresh copy of the sample group runs (avoids shared mutable global state).
List<GroupRun> get runs => buildInitialRuns();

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
  late final List<GroupRun> _runs = buildInitialRuns();
  final Map<GroupRun, PaceGroup> _mine = {};

  void _rsvp(GroupRun run, PaceGroup group) => setState(() {
    final prev = _mine[run];
    if (prev != null) prev.going--;
    if (prev == group) {
      _mine.remove(run);
    } else {
      group.going++;
      _mine[run] = group;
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
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lakeside Run Club'),
        backgroundColor: cs.primaryContainer,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const .all(16),
            children: [
              const DemoBanner(),
              const SizedBox(height: 16),
              Text("This week's group runs", style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              const Text(
                'Pick your pace group and tap "I\'m in" so the leader knows who to wait for.',
              ),
              const SizedBox(height: 12),
              for (final run in _runs)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: .circular(12),
                    side: BorderSide(color: cs.outlineVariant),
                  ),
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
                                    style: textTheme.titleLarge,
                                  ),
                                  Text(
                                    '${run.place} · ${run.distance}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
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
                        const SizedBox(height: 10),
                        for (final group in run.groups)
                          _PaceGroupRow(
                            group: group,
                            isGoing: _mine[run] == group,
                            onTap: () => _rsvp(run, group),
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
        ),
      ),
    );
  }
}

class _PaceGroupRow extends StatelessWidget {
  const _PaceGroupRow({
    required this.group,
    required this.isGoing,
    required this.onTap,
  });

  final PaceGroup group;
  final bool isGoing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '${group.name}, ${group.pace}, ${group.going} going',
      child: Container(
        margin: const .only(bottom: 8),
        padding: const .symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isGoing
              ? cs.primaryContainer.withValues(alpha: 0.45)
              : Colors.transparent,
          borderRadius: .circular(10),
          border: Border.all(color: isGoing ? cs.primary : cs.outlineVariant),
        ),
        child: Wrap(
          alignment: .spaceBetween,
          crossAxisAlignment: .center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: .min,
              children: [
                Icon(Icons.directions_run, color: cs.primary),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${group.name} (${group.pace})',
                        style: textTheme.titleSmall,
                      ),
                      Text(
                        '${group.going} going',
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isGoing)
              FilledButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.check),
                label: const Text('Going'),
              )
            else
              OutlinedButton(onPressed: onTap, child: const Text("I'm in")),
          ],
        ),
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
      borderRadius: .circular(10),
      border: Border.all(color: const Color(0xFFE6C86E)),
    ),
    child: const Row(
      crossAxisAlignment: .start,
      children: [
        Icon(Icons.info_outline_rounded, color: Color(0xFF4A3600), size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Demo, fake data. Lakeside Run Club is made up, and RSVPs stay on this screen only.',
            style: TextStyle(color: Color(0xFF4A3600), fontWeight: .w600),
          ),
        ),
      ],
    ),
  );
}
