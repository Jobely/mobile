import 'package:jobely/features/assistant/domain/assistant_models.dart';

/// Jobe, l'assistant des responsables. Le serveur applique les droits de
/// l'utilisateur et n'envoie jamais de salaire ni de motif d'absence à l'IA.
abstract interface class AssistantRepository {
  Future<AssistantOverview> load();

  /// Question enregistrée et réponse, avec les messages utilisés aujourd'hui.
  Future<({List<AssistantMessage> messages, AssistantUsage usage})> ask(
    String question,
  );

  /// Efface sa conversation ; ne rend pas de messages.
  Future<void> clear();

  /// Propriétaire seulement.
  Future<AssistantOverview> setEnabled({required bool enabled});
}
