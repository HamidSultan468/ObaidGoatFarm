import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';

/// Static app information — real version/build data, no placeholder content.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.abTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Chawli3D(
                        gold: true,
                        width: 48,
                        height: 48,
                        radius: 12,
                        child: Center(child: Chawli3DIcon(Icons.pets_rounded, size: 26, dark: true)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.appTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: ChawliColors.goldHi)),
                            Text(context.l10n.abTagline, style: const TextStyle(fontSize: 12.5, color: ChawliColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _InfoRow(label: context.l10n.abVersion, value: '1.0.0'),
                  _InfoRow(label: context.l10n.abPlatform, value: context.l10n.abPlatformValue),
                  _InfoRow(label: context.l10n.abModules, value: context.l10n.abModulesValue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: ChawliColors.muted, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: ChawliColors.text, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
