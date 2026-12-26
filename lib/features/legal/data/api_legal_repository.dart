import 'dart:ui';

import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/legal/domain/legal_models.dart';
import 'package:jobely/features/legal/domain/legal_repository.dart';

/// Mêmes textes que sur le site, dans la langue de l'application.
class ApiLegalRepository implements LegalRepository {
  const ApiLegalRepository(this._api);

  final ApiClient _api;

  @override
  Future<LegalText> load(LegalDocument document, Locale locale) async {
    final JsonMap json = await _api.public(
      'GET',
      document.path,
      query: <String, String>{
        'lang': locale.languageCode == 'en' ? 'en' : 'fr',
      },
    );
    return LegalText(
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      summary: json['summary'] as String,
      sections: <LegalSection>[
        for (final JsonMap s
            in (json['sections'] as List<dynamic>).cast<JsonMap>())
          LegalSection(title: s['title'] as String, body: s['body'] as String),
      ],
    );
  }
}

/// Versions en vigueur des deux textes.
Future<LegalVersions> loadLegalVersions(ApiClient api) async {
  final List<JsonMap> texts = await Future.wait(<Future<JsonMap>>[
    for (final LegalDocument d in LegalDocument.values)
      api.public('GET', d.path),
  ]);
  return (
    terms: texts[LegalDocument.terms.index]['version'] as String,
    privacy: texts[LegalDocument.privacy.index]['version'] as String,
  );
}

JsonMap legalVersionsToJson(LegalVersions? v) => <String, dynamic>{
  'termsVersion': v?.terms,
  'privacyPolicyVersion': v?.privacy,
};
