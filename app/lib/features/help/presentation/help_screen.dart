import 'package:flutter/material.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static List<(IconData, String, String)> _topics(AppLocalizations l) => [
    (Icons.account_balance_wallet_rounded, l.hpT1, l.hpB1),
    (Icons.pets_rounded, l.hpT2, l.hpB2),
    (Icons.agriculture_rounded, l.hpT3, l.hpB3),
    (Icons.cloud_upload_rounded, l.hpT4, l.hpB4),
    (Icons.smart_toy_rounded, l.hpT5, l.hpB5),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.hpTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(context.l10n.hpSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: _topics(context.l10n).length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final (icon, title, body) = _topics(context.l10n)[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(body, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
