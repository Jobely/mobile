class PolicySection {
  const PolicySection({required this.title, required this.body});

  final String title;
  final String body;
}

/// Contenu juridique fourni par le serveur (versionné, jamais écrit dans l'app).
class PrivacyPolicy {
  const PrivacyPolicy({
    required this.lastUpdated,
    required this.summary,
    required this.sections,
  });

  final DateTime lastUpdated;
  final String summary;
  final List<PolicySection> sections;
}
