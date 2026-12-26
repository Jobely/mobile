import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/providers/provider_options.dart';
import 'package:jobely/features/assistant/data/unconfigured_assistant_repository.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

final Provider<AssistantRepository> assistantRepositoryProvider =
    Provider<AssistantRepository>(
      (Ref ref) => const UnconfiguredAssistantRepository(),
    );

/// Conversation avec Jobe, gardée par le serveur : fermer la page ne perd rien.
/// Les actions lèvent l'erreur ; la page l'affiche.
class AssistantChat extends AsyncNotifier<AssistantOverview> {
  AssistantRepository get _repository => ref.read(assistantRepositoryProvider);

  @override
  Future<AssistantOverview> build() {
    // Gardée pendant une attente : jamais montrée à la personne suivante.
    ref.watch(sessionKeyProvider);
    return _repository.load();
  }

  Future<void> send(String question) async {
    final AssistantOverview before = state.requireValue;
    if (before.pending != null) return;
    // Changer d'onglet pendant l'attente ne perd pas la réponse.
    final Ref ref = this.ref;
    final KeepAliveLink link = ref.keepAlive();
    state = AsyncData<AssistantOverview>(before.waiting(question));
    try {
      final (:List<AssistantMessage> messages, :AssistantUsage usage) =
          await _repository.ask(question);
      if (ref.mounted) {
        state = AsyncData<AssistantOverview>(before.answered(messages, usage));
      }
    } on Object {
      if (!ref.mounted) return;
      final AssistantOverview? now = await _reload();
      if (!ref.mounted) return;
      state = AsyncData<AssistantOverview>(now ?? before);
      // Réponse perdue en route : elle est bien dans la conversation.
      if (now != null && _received(before, now, question)) return;
      rethrow;
    } finally {
      link.close();
    }
  }

  Future<void> clear() async {
    await _repository.clear();
    if (ref.mounted) {
      state = AsyncData<AssistantOverview>(state.requireValue.cleared());
    }
  }

  Future<void> setEnabled({required bool enabled}) async {
    final AssistantOverview now = await _repository.setEnabled(
      enabled: enabled,
    );
    if (ref.mounted) state = AsyncData<AssistantOverview>(now);
  }

  Future<AssistantOverview?> _reload() async {
    try {
      return await _repository.load();
    } on AppFailure {
      return null;
    }
  }

  static bool _received(
    AssistantOverview before,
    AssistantOverview now,
    String question,
  ) {
    final Iterable<AssistantMessage> mine = now.messages.where(
      (AssistantMessage m) => m.mine,
    );
    return mine.isNotEmpty &&
        mine.last.text == question &&
        before.messages.every((AssistantMessage m) => m.id != mine.last.id);
  }
}

final AsyncNotifierProvider<AssistantChat, AssistantOverview>
assistantChatProvider =
    AsyncNotifierProvider.autoDispose<AssistantChat, AssistantOverview>(
      AssistantChat.new,
      retry: noRetry,
    );
