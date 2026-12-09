import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:image_picker/image_picker.dart';

/// Document scanning, ported from Tangent Smart Scanner's approach: Google's
/// ML Kit document scanner (the same `GmsDocumentScanner` that project's
/// `DocumentScanLauncher.kt` uses) gives auto edge detection, perspective
/// correction, crop/rotate and filters in Play Services' own full-screen UI —
/// it owns its camera, so the app needs no camera permission for it. Where it
/// is not available (iOS, desktop, a phone without Play Services) the scanner
/// falls back to a plain camera photo through image_picker.
///
/// QR/barcode reading mirrors that project's `BarcodeDetector.kt` (ML Kit
/// Barcode Scanning, on-device).

/// Why a scan produced nothing.
enum ScanFailureKind { cancelled, permissionDenied, unavailable, failed }

class ScanFailure implements Exception {
  const ScanFailure(this.kind, [this.message]);
  final ScanFailureKind kind;
  final String? message;

  @override
  String toString() => 'ScanFailure($kind${message == null ? '' : ': $message'})';
}

/// ML Kit's scanner UI only exists on Android (Google Play Services).
bool get documentScannerSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// On-device barcode reading exists on Android and iOS.
bool get barcodeScanningSupported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Maps a platform error from the scanner / camera plugins to what the user should be told.
ScanFailure scanFailureFrom(Object error) {
  if (error is ScanFailure) return error;
  if (error is PlatformException) {
    final text = '${error.code} ${error.message ?? ''}'.toLowerCase();
    if (text.contains('cancel')) return const ScanFailure(ScanFailureKind.cancelled);
    if (text.contains('denied') || text.contains('permission') || text.contains('access')) {
      return ScanFailure(ScanFailureKind.permissionDenied, error.message);
    }
    if (text.contains('unavailable') || text.contains('not available') || text.contains('play services') || text.contains('module') || text.contains('failed to start')) {
      return ScanFailure(ScanFailureKind.unavailable, error.message);
    }
    return ScanFailure(ScanFailureKind.failed, error.message ?? error.code);
  }
  if (error is MissingPluginException || error is UnsupportedError) return ScanFailure(ScanFailureKind.unavailable, error.toString());
  return ScanFailure(ScanFailureKind.failed, error.toString());
}

class ScannerService {
  const ScannerService();

  /// Scans up to [pageLimit] pages; returns their JPEG file paths in order.
  /// Throws [ScanFailure] (kind [ScanFailureKind.cancelled] when the user backs out).
  Future<List<String>> scanPages({int pageLimit = 20}) async {
    if (documentScannerSupported) {
      final scanner = DocumentScanner(
        options: DocumentScannerOptions(documentFormats: const {DocumentFormat.jpeg}, mode: ScannerMode.full, pageLimit: pageLimit, isGalleryImport: true),
      );
      try {
        final result = await scanner.scanDocument();
        final images = result.images ?? const <String>[];
        if (images.isEmpty) throw const ScanFailure(ScanFailureKind.cancelled);
        return images.map((p) => p.startsWith('file://') ? Uri.parse(p).toFilePath() : p).toList();
      } catch (error) {
        final failure = scanFailureFrom(error);
        // No Play Services scanner module on this phone: fall back to the camera.
        if (failure.kind == ScanFailureKind.unavailable) return _cameraPhoto();
        throw failure;
      } finally {
        await scanner.close();
      }
    }
    return _cameraPhoto();
  }

  /// One photo from the gallery (for documents already on the phone).
  Future<List<String>> pickFromGallery() => _pick(ImageSource.gallery);

  Future<List<String>> _cameraPhoto() => _pick(ImageSource.camera);

  Future<List<String>> _pick(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 90);
      if (picked == null) throw const ScanFailure(ScanFailureKind.cancelled);
      return [picked.path];
    } catch (error) {
      throw scanFailureFrom(error);
    }
  }

  /// QR codes and barcodes in a photo. URLs come back as the raw value.
  Future<List<String>> readBarcodes(String imagePath) async {
    if (!barcodeScanningSupported) throw const ScanFailure(ScanFailureKind.unavailable);
    final scanner = BarcodeScanner();
    try {
      final codes = await scanner.processImage(InputImage.fromFilePath(imagePath));
      return codes.map((c) => c.rawValue ?? c.displayValue ?? '').where((v) => v.isNotEmpty).toSet().toList();
    } catch (error) {
      throw scanFailureFrom(error);
    } finally {
      await scanner.close();
    }
  }
}
