import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/secure_storage_provider.dart';

const _storageKey = 'font_scale';

/// The allowed range. 1.0 is the design size; the limits keep every screen
/// usable (below 0.85 text becomes unreadable, above 1.5 phone layouts clip).
const double minFontScale = 0.85;
const double maxFontScale = 1.5;

/// The four presets shown as quick buttons next to the slider.
const fontScalePresets = <double>[0.9, 1.0, 1.2, 1.4];

/// The user's own text-size choice, multiplied with the device's accessibility
/// setting (so a phone already set to "large text" stays large). Saved on the
/// device, applied to the whole app by `MaterialApp.builder` in `main.dart`.
final fontScaleProvider = NotifierProvider<FontScaleController, double>(FontScaleController.new);

class FontScaleController extends Notifier<double> {
  @override
  double build() {
    _loadSaved();
    return 1.0;
  }

  Future<void> _loadSaved() async {
    final saved = double.tryParse(await ref.read(secureStorageProvider).read(_storageKey) ?? '');
    if (saved != null) state = saved.clamp(minFontScale, maxFontScale);
  }

  void setScale(double value) {
    state = value.clamp(minFontScale, maxFontScale);
    ref.read(secureStorageProvider).write(_storageKey, state.toStringAsFixed(2));
  }
}

/// Wraps the app so every `Text` follows [fontScaleProvider].
Widget applyFontScale(BuildContext context, Widget? child, double scale) {
  final media = MediaQuery.of(context);
  return MediaQuery(
    data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1) * scale)),
    child: child ?? const SizedBox.shrink(),
  );
}
