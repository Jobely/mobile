/// Réponse de l'assistant : toujours une suggestion à vérifier par un humain.
class AssistantAnswer {
  const AssistantAnswer({required this.text});

  final String text;
}

/// L'assistant applique les permissions de l'utilisateur côté serveur
/// (aucun accès aux salaires sans permission).
abstract interface class AssistantRepository {
  Future<AssistantAnswer> ask(String question);
}
