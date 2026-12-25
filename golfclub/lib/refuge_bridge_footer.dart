// material_ui is not shipped as a standalone pub package yet.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shared "Part of Refuge" bridge footer linking club demos to Refuge (`#2`).
class RefugeBridgeFooter extends StatelessWidget {
  const RefugeBridgeFooter({
    required this.inThisDemo,
    required this.privacyNote,
    required this.onOpenUrl,
    super.key,
  });

  /// Canonical full community demo URL.
  static const communityDemoUrl = 'https://demo.refugesite.com';

  /// Canonical Refuge overview URL.
  static const aboutRefugeUrl = 'https://salesdemo.refugesite.com';

  /// Honest summary of the single feature shown in this demo app.
  final String inThisDemo;

  /// Honest note describing what stays local vs what leaves the screen.
  final String privacyNote;

  /// Handler that opens an external URL in a new browser tab.
  final bool Function(String url) onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      key: const ValueKey('refuge_bridge_footer'),
      elevation: 0,
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text.rich(
              TextSpan(
                style: theme.textTheme.bodyMedium,
                children: const [
                  TextSpan(text: 'This is one feature of '),
                  TextSpan(
                    text: 'Refuge',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: ', a home for clubs, ministries and groups.'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  key: const ValueKey('bridge_community_demo_link'),
                  onPressed: () => onOpenUrl(communityDemoUrl),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('See the full community demo'),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('bridge_about_refuge_link'),
                  onPressed: () => onOpenUrl(aboutRefugeUrl),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('About Refuge'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'In this demo:',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: .bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(inThisDemo, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'Soon:',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: .bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Messages/DMs, events, group video.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              privacyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
