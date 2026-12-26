/// Textes écrits et versionnés par le serveur (jamais dans l'app).
enum LegalDocument {
  terms('/legal/terms'),
  privacy('/legal/privacy-policy');

  const LegalDocument(this.path);

  final String path;
}

/// Versions affichées à la personne, renvoyées au serveur comme preuve d'accord.
typedef LegalVersions = ({String terms, String privacy});

class LegalSection {
  const LegalSection({required this.title, required this.body});

  final String title;
  final String body;
}

class LegalText {
  const LegalText({
    required this.lastUpdated,
    required this.summary,
    required this.sections,
  });

  final DateTime lastUpdated;
  final String summary;
  final List<LegalSection> sections;
}
