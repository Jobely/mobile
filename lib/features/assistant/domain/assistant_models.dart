/// Message d'une conversation avec Jobe. Une réponse est toujours une
/// suggestion à vérifier par un humain.
class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.mine,
    required this.text,
  });

  final String id;
  final bool mine;
  final String text;
}

/// Ce qui attend l'utilisateur, calculé par le serveur sans IA.
class AssistantTodo {
  const AssistantTodo({
    this.hoursToReview = 0,
    this.hoursToAnswer = 0,
    this.leaveToReview = 0,
    this.monthToClose,
  });

  final int hoursToReview;
  final int hoursToAnswer;
  final int leaveToReview;
  final DateTime? monthToClose;

  bool get isEmpty =>
      hoursToReview == 0 &&
      hoursToAnswer == 0 &&
      leaveToReview == 0 &&
      monthToClose == null;
}

typedef AssistantUsage = ({int used, int? limit});

class AssistantOverview {
  const AssistantOverview({
    required this.available,
    required this.enabled,
    required this.canEnable,
    required this.usage,
    this.todo = const AssistantTodo(),
    this.messages = const <AssistantMessage>[],
    this.pending,
  });

  /// Faux : le service d'IA n'est pas configuré sur le serveur.
  final bool available;

  /// Le propriétaire a activé Jobe pour l'entreprise.
  final bool enabled;
  final bool canEnable;
  final AssistantUsage usage;
  final AssistantTodo todo;
  final List<AssistantMessage> messages;

  /// Question envoyée, réponse attendue.
  final String? pending;

  bool get ready => available && enabled;

  /// Messages restants aujourd'hui ; `null` : illimité.
  int? get remaining => usage.limit == null
      ? null
      : (usage.limit! - usage.used).clamp(0, usage.limit!);

  AssistantOverview waiting(String question) => _with(pending: question);

  AssistantOverview answered(
    List<AssistantMessage> added,
    AssistantUsage usage,
  ) => _with(messages: <AssistantMessage>[...messages, ...added], usage: usage);

  AssistantOverview cleared() => _with(messages: const <AssistantMessage>[]);

  /// [pending] est effacé s'il n'est pas donné.
  AssistantOverview _with({
    List<AssistantMessage>? messages,
    AssistantUsage? usage,
    String? pending,
  }) => AssistantOverview(
    available: available,
    enabled: enabled,
    canEnable: canEnable,
    usage: usage ?? this.usage,
    todo: todo,
    messages: messages ?? this.messages,
    pending: pending,
  );
}
