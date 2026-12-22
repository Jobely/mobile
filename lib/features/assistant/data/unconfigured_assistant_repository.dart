import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';

class UnconfiguredAssistantRepository implements AssistantRepository {
  const UnconfiguredAssistantRepository();

  @override
  Future<AssistantAnswer> ask(String question) => notConfigured();
}
