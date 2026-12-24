import 'package:flutter/foundation.dart';

/// Adresse de l'API, fournie à la compilation :
/// `flutter run --dart-define=JOBELY_API_URL=http://10.0.2.2:3000`.
///
/// Sans adresse, l'application garde ses dépôts « non configurés ».
abstract final class ApiConfig {
  static const String _url = String.fromEnvironment('JOBELY_API_URL');

  static bool get isConfigured => _url.isNotEmpty;

  /// Hors debug, seule une adresse chiffrée est acceptée.
  static Uri get baseUrl => parse(_url, allowHttp: kDebugMode);

  @visibleForTesting
  static Uri parse(String url, {required bool allowHttp}) {
    final Uri uri = Uri.parse(url);
    final bool allowed =
        uri.isScheme('https') || (allowHttp && uri.isScheme('http'));
    if (!allowed || uri.host.isEmpty) {
      throw StateError('JOBELY_API_URL doit être une adresse https.');
    }
    return uri;
  }
}
