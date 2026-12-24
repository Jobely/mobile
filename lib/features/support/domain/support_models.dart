class ContactInfo {
  const ContactInfo({required this.email});

  /// Adresse de l'équipe (configurée côté serveur).
  final String email;
}

class ContactMessage {
  const ContactMessage({
    required this.to,
    required this.subject,
    required this.body,
  });

  final String to;
  final String subject;
  final String body;
}
