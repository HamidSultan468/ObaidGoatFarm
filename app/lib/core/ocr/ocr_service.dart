import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// On-device text recognition (Google ML Kit, bundled free with the app —
/// no paid API, no network call). ML Kit only ships an Android/iOS engine;
/// see [ocrSupported] for the honest platform check (same pattern as
/// `device_info.dart`'s `devicePlatform()`).
bool get ocrSupported =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Reads the text in a photo at [imagePath]. Throws if [ocrSupported] is false —
/// callers must check first so they can offer the "type it manually" fallback instead.
Future<String> recognizeTextInImage(String imagePath) async {
  if (!ocrSupported) {
    throw UnsupportedError('On-device text recognition needs the Android or iOS app.');
  }
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
    return result.text;
  } finally {
    await recognizer.close();
  }
}
