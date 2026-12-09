import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'token_storage.dart';

/// A single shared [TokenStorage] instance for small persisted UI
/// preferences (theme, locale) that aren't security-sensitive but reuse
/// this already-available, already-tested storage abstraction rather than
/// adding a new dependency for a handful of key/value pairs.
final secureStorageProvider = Provider<TokenStorage>((ref) => SecureTokenStorage());
