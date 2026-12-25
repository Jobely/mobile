enum PushPermission { notAsked, denied, granted }

/// Service d'envoi du téléphone (Firebase). Aucun appel réseau avant [register].
abstract interface class PushMessaging {
  /// `false` : cette version de l'application n'est pas reliée à Firebase.
  Future<bool> start();

  /// Demande un identifiant pour ce téléphone ; il arrive par [registrations].
  Future<void> register();

  Stream<String> get registrations;

  /// Ce téléphone ne reçoit plus rien. Sans effet s'il n'était pas inscrit.
  Future<void> unregister();

  Future<PushPermission> permission();

  Future<PushPermission> askPermission();

  /// Arrivée pendant que l'application est ouverte : rien ne s'affiche.
  Stream<void> get received;

  /// Appui sur une notification, même celle qui a lancé l'application. La
  /// valeur est la notification à ouvrir, ou `null` s'il y en a plusieurs.
  Stream<String?> get opened;
}
