import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../l10n/active_locale.dart';
import '../l10n/l10n_context.dart';

/// A mic button that turns the phone's own speech recognition (free, built
/// into the OS/browser — no paid API, no server round-trip) into live text.
/// Works the same everywhere the app ships (Android, iOS, Windows, macOS,
/// Web); where the device has no microphone or recognition isn't available,
/// [onUnavailable] fires so the caller can fall back to typing.
class VoiceInputButton extends StatefulWidget {
  const VoiceInputButton({super.key, required this.onResult, this.onUnavailable, this.onListeningChanged});

  /// Called repeatedly as recognition improves its guess, and once more with
  /// the final transcript when the user stops speaking.
  final void Function(String text) onResult;
  final void Function(String reason)? onUnavailable;
  final void Function(bool listening)? onListeningChanged;

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  final _speech = SpeechToText();
  bool _listening = false;
  bool _initTried = false;

  void _stopListening({String? failureReason}) {
    if (!mounted || !_listening) return;
    setState(() => _listening = false);
    widget.onListeningChanged?.call(false);
    if (failureReason != null) widget.onUnavailable?.call(failureReason);
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      _stopListening();
      return;
    }
    if (!_initTried) {
      _initTried = true;
      final available = await _speech.initialize(
        onError: (error) => _stopListening(failureReason: currentL10n().vcCouldNotListen),
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') _stopListening();
        },
      );
      if (!available) {
        widget.onUnavailable?.call(currentL10n().vcUnavailable);
        return;
      }
    }
    if (!_speech.isAvailable) {
      widget.onUnavailable?.call(currentL10n().vcUnavailable);
      return;
    }
    setState(() => _listening = true);
    widget.onListeningChanged?.call(true);
    try {
      await _speech.listen(
        onResult: (result) => widget.onResult(result.recognizedWords),
        listenOptions: SpeechListenOptions(listenFor: const Duration(seconds: 30), pauseFor: const Duration(seconds: 4)),
      );
    } catch (error) {
      _stopListening(failureReason: currentL10n().vcCouldNotListen);
    }
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _listening ? context.l10n.vcStop : context.l10n.vcSpeak,
      onPressed: _toggle,
      icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded, color: _listening ? Theme.of(context).colorScheme.error : null),
    );
  }
}
