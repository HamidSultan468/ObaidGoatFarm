import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

/// A centred load-error state: an icon, the error message and a Retry button.
/// Use it in `AsyncValue.when(error: ...)` so the user can try again after a
/// network failure instead of being stuck on a static message.
class ErrorRetryView extends StatefulWidget {
  const ErrorRetryView({super.key, required this.message, required this.onRetry, this.busy = false});

  final String message;
  final VoidCallback onRetry;

  /// True while the retry is running (a refreshing provider keeps its error
  /// until the new result arrives): a spinner replaces the button so the tap
  /// visibly did something.
  final bool busy;

  @override
  State<ErrorRetryView> createState() => _ErrorRetryViewState();
}

class _ErrorRetryViewState extends State<ErrorRetryView> {
  /// A failed retry can come back within a few milliseconds (server refused
  /// the connection); keep the spinner up briefly so the tap is noticed.
  static const _minSpin = Duration(milliseconds: 700);
  Timer? _spin;

  void _retry() {
    setState(() => _spin = Timer(_minSpin, () => mounted ? setState(() => _spin = null) : null));
    widget.onRetry();
  }

  @override
  void dispose() {
    _spin?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spinning = widget.busy || _spin != null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(widget.message, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            // The button keeps its space while the spinner shows, so nothing jumps.
            Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: !spinning,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: OutlinedButton.icon(
                    onPressed: spinning ? null : _retry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(AppLocalizations.of(context)!.commonRetry),
                  ),
                ),
                if (spinning) const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
