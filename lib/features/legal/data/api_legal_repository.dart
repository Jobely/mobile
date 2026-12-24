import 'dart:ui';

import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

/// Texte écrit et versionné par le serveur, dans la langue de l'application.
class ApiLegalRepository implements LegalRepository {
  const ApiLegalRepository(this._api);

  final ApiClient _api;

  @override
  Future<PrivacyPolicy> loadPrivacyPolicy(Locale locale) async {
    final JsonMap json = await _api.public(
      'GET',
      '/legal/privacy-policy',
      query: <String, String>{
        'lang': locale.languageCode == 'en' ? 'en' : 'fr',
      },
    );
    return PrivacyPolicy(
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      summary: json['summary'] as String,
      sections: <PolicySection>[
        for (final JsonMap s
            in (json['sections'] as List<dynamic>).cast<JsonMap>())
          PolicySection(title: s['title'] as String, body: s['body'] as String),
      ],
    );
  }
}
