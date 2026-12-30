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

/// Returns a fresh mutable list of sample tee times for each mounted screen.
List<TeeTime> buildInitialTeeTimes() => [
  TeeTime('7:30 AM', ['Sam R.', 'Dana K.', 'Lee M.', 'Pat O.']),
  TeeTime('7:40 AM', ['Chris B.', 'Alex T.']),
  TeeTime('7:50 AM', ['Jordan P.']),
  TeeTime('8:00 AM', []),
  TeeTime('8:10 AM', ['Morgan W.', 'Riley S.', 'Casey D.']),
  TeeTime('8:20 AM', []),
];

/// Fresh copy of the sample tee times (avoids shared mutable global state).
List<TeeTime> get teeTimes => buildInitialTeeTimes();

class TeeSheetPage extends StatefulWidget {
  const TeeSheetPage({super.key, this.onOpenUrl});

  final bool Function(String url)? onOpenUrl;

  @override
  State<TeeSheetPage> createState() => _TeeSheetPageState();
}

class _TeeSheetPageState extends State<TeeSheetPage> {
  static const _me = 'You';
  late final List<TeeTime> _teeTimes = buildInitialTeeTimes();

  void _toggle(TeeTime slot) => setState(() {
    if (slot.players.contains(_me)) {
      slot.players.remove(_me);
    } else if (slot.players.length < 4) {
      for (final other in _teeTimes) {
        other.players.remove(_me);
      }
      slot.players.add(_me);
    }
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cedar Hollow Golf Club'),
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
              Text(
                "Saturday men's and women's league tee sheet",
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              const Text(
                'Up to four players per tee time. Tap "Sign up" to grab a spot; tap again to give it back.',
              ),
              const SizedBox(height: 12),
              for (final slot in _teeTimes)
                _TeeTimeCard(
                  slot: slot,
                  isSignedUp: slot.players.contains(_me),
                  onToggle: () => _toggle(slot),
                ),
              const SizedBox(height: 16),
              RefugeBridgeFooter(
                inThisDemo:
                    'Weekly tee-time sheet (four players per tee time).',
                privacyNote:
                    'Sign-ups stay on this screen only — nothing you tap here is saved or sent.',
                onOpenUrl: widget.onOpenUrl ?? external_link.openExternalUrl,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeeTimeCard extends StatelessWidget {
  const _TeeTimeCard({
    required this.slot,
    required this.isSignedUp,
    required this.onToggle,
  });

  final TeeTime slot;
  final bool isSignedUp;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isFull = slot.players.length >= 4 && !isSignedUp;
    return Semantics(
      container: true,
      label:
          '${slot.time}, ${slot.players.length} of 4 players${isFull ? ', full' : ''}',
      child: Card(
        elevation: 0,
        color: isSignedUp ? cs.primaryContainer.withValues(alpha: 0.45) : null,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(12),
          side: BorderSide(color: isSignedUp ? cs.primary : cs.outlineVariant),
        ),
        child: Padding(
          padding: const .all(14),
          child: Wrap(
            alignment: .spaceBetween,
            crossAxisAlignment: .center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: .min,
                children: [
                  CircleAvatar(
                    backgroundColor: isFull
                        ? cs.surfaceContainerHighest
                        : cs.primaryContainer,
                    foregroundColor: isFull
                        ? cs.onSurfaceVariant
                        : cs.onPrimaryContainer,
                    child: Text('${slot.players.length}/4'),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(slot.time, style: textTheme.titleMedium),
                        Text(
                          slot.players.isEmpty
                              ? 'Open'
                              : slot.players.join(', '),
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isSignedUp)
                FilledButton.icon(
                  onPressed: onToggle,
                  icon: const Icon(Icons.check),
                  label: const Text('Signed up'),
                )
              else if (isFull)
                Container(
                  padding: const .symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.errorContainer,
                    borderRadius: .circular(999),
                  ),
                  child: Text(
                    'Full',
                    style: textTheme.labelMedium?.copyWith(
                      color: cs.onErrorContainer,
                      fontWeight: .w700,
                    ),
                  ),
                )
              else
                OutlinedButton(
                  onPressed: onToggle,
                  child: const Text('Sign up'),
                ),
            ],
          ),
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
            'Demo, fake data. Cedar Hollow Golf Club and its members are made up, and sign-ups stay on this screen only.',
            style: TextStyle(color: Color(0xFF4A3600), fontWeight: .w600),
          ),
        ),
      ],
    ),
  );
}
