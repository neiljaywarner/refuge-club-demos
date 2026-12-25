// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'external_link_stub.dart'
    if (dart.library.js_interop) 'external_link_web.dart'
    as external_link;
import 'refuge_bridge_footer.dart';

void main() => runApp(const GolfClubApp());

class GolfClubApp extends StatelessWidget {
  const GolfClubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cedar Hollow Golf Club (demo)',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF2E7D32),
      useMaterial3: true,
    ),
    home: const TeeSheetPage(),
  );
}

class TeeTime {
  TeeTime(this.time, this.players);
  final String time;
  final List<String> players; // max 4
}

// Fake data only.
final teeTimes = <TeeTime>[
  TeeTime('7:30 AM', ['Sam R.', 'Dana K.', 'Lee M.', 'Pat O.']),
  TeeTime('7:40 AM', ['Chris B.', 'Alex T.']),
  TeeTime('7:50 AM', ['Jordan P.']),
  TeeTime('8:00 AM', []),
  TeeTime('8:10 AM', ['Morgan W.', 'Riley S.', 'Casey D.']),
  TeeTime('8:20 AM', []),
];

class TeeSheetPage extends StatefulWidget {
  const TeeSheetPage({super.key, this.onOpenUrl});

  final bool Function(String url)? onOpenUrl;

  @override
  State<TeeSheetPage> createState() => _TeeSheetPageState();
}

class _TeeSheetPageState extends State<TeeSheetPage> {
  static const me = 'You';

  void _toggle(TeeTime t) => setState(() {
    if (t.players.contains(me)) {
      t.players.remove(me);
    } else {
      for (final o in teeTimes) {
        o.players.remove(me);
      }
      t.players.add(me);
    }
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cedar Hollow Golf Club'),
        backgroundColor: cs.primaryContainer,
      ),
      body: ListView(
        padding: const .all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 12),
          Text(
            'Saturday men\'s and women\'s league tee sheet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text(
            'Up to four players per tee time. Tap "Sign up" to grab a spot; tap again to give it back.',
          ),
          const SizedBox(height: 12),
          for (final t in teeTimes)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${t.players.length}/4')),
                title: Text(
                  t.time,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                subtitle: Text(
                  t.players.isEmpty ? 'Open' : t.players.join(', '),
                ),
                trailing: t.players.contains(me)
                    ? FilledButton.icon(
                        onPressed: () => _toggle(t),
                        icon: const Icon(Icons.check),
                        label: const Text('Signed up'),
                      )
                    : t.players.length >= 4
                    ? const Text('Full')
                    : OutlinedButton(
                        onPressed: () => _toggle(t),
                        child: const Text('Sign up'),
                      ),
              ),
            ),
          const SizedBox(height: 16),
          RefugeBridgeFooter(
            inThisDemo: 'Weekly tee-time sheet (four players per tee time).',
            privacyNote:
                'Sign-ups stay on this screen only — nothing you tap here is saved or sent.',
            onOpenUrl: widget.onOpenUrl ?? external_link.openExternalUrl,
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
      'Demo, fake data. Cedar Hollow Golf Club and its members are made up, and sign-ups stay on this screen only.',
      style: TextStyle(fontWeight: .bold),
    ),
  );
}
