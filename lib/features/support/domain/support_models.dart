class ContactTopic {
  const ContactTopic({required this.id, required this.label});

  final String id;
  final String label;
}

class ContactInfo {
  const ContactInfo({required this.responseHours, required this.topics});

  /// Délai de réponse annoncé (configurable côté serveur).
  final int responseHours;
  final List<ContactTopic> topics;
}

class ContactMessage {
  const ContactMessage({
    required this.topicId,
    required this.name,
    required this.email,
    required this.message,
  });

  final String topicId;
  final String name;
  final String email;
  final String message;
}
