import 'package:flutter/material.dart';

void main() => runApp(const RunClubApp());

class RunClubApp extends StatelessWidget {
  const RunClubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Lakeside Run Club (demo)',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFFE4572E), useMaterial3: true),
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
  GroupRun(this.day, this.time, this.title, this.place, this.distance, this.groups);
  final String day, time, title, place, distance;
  final List<PaceGroup> groups;
}

// Fake data only.
final runs = <GroupRun>[
  GroupRun('Tuesday', '6:00 AM', 'Track Tuesday', 'High school track', '4-5 mi', [
    PaceGroup('Easy', '11:00+ /mi', 6),
    PaceGroup('Steady', '9:30 /mi', 9),
    PaceGroup('Fast', '8:00 /mi', 4),
  ]),
  GroupRun('Thursday', '6:00 PM', 'Social Run', 'Lakeside Coffee', '3 mi', [
    PaceGroup('Walk/Run', '13:00+ /mi', 5),
    PaceGroup('Easy', '11:00 /mi', 11),
    PaceGroup('Steady', '9:30 /mi', 7),
  ]),
  GroupRun('Saturday', '7:00 AM', 'Long Run', 'Trailhead parking lot', '6-12 mi', [
    PaceGroup('Easy', '11:00+ /mi', 8),
    PaceGroup('Steady', '9:30 /mi', 12),
    PaceGroup('Fast', '8:00 /mi', 6),
  ]),
];

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Lakeside Run Club'), backgroundColor: cs.primaryContainer),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 12),
          Text('This week\'s group runs', style: Theme.of(context).textTheme.headlineSmall),
          const Text('Pick your pace group and tap "I\'m in" so the leader knows who to wait for.'),
          const SizedBox(height: 12),
          for (final run in runs)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${run.day} ${run.time}: ${run.title}', style: Theme.of(context).textTheme.titleLarge),
                  Text('${run.place} · ${run.distance}'),
                  const SizedBox(height: 8),
                  for (final g in run.groups)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.directions_run),
                      title: Text('${g.name} (${g.pace})'),
                      subtitle: Text('${g.going} going'),
                      trailing: _mine[run] == g
                          ? FilledButton.icon(onPressed: () => _rsvp(run, g), icon: const Icon(Icons.check), label: const Text('Going'))
                          : OutlinedButton(onPressed: () => _rsvp(run, g), child: const Text("I'm in")),
                    ),
                ]),
              ),
            ),
          const SizedBox(height: 16),
          const Text('A Refuge demo. Nothing you tap here is saved or sent.', textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFF3C4), borderRadius: BorderRadius.circular(8)),
        child: const Text('Demo, fake data. Lakeside Run Club is made up, and RSVPs stay on this screen only.',
            style: TextStyle(fontWeight: FontWeight.bold)),
      );
}
