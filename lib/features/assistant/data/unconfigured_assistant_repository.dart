import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';

class UnconfiguredAssistantRepository implements AssistantRepository {
  const UnconfiguredAssistantRepository();

  @override
  Future<AssistantOverview> load() => notConfigured();

  @override
  Future<({List<AssistantMessage> messages, AssistantUsage usage})> ask(
    String question,
  ) => notConfigured();

  @override
  Future<void> clear() => notConfigured();

  @override
  Future<AssistantOverview> setEnabled({required bool enabled}) =>
      notConfigured();
}
