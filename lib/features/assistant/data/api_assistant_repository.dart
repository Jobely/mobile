import 'package:jobely/core/network/api_client.dart';
import 'package:jobely/features/assistant/domain/assistant_models.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';

class ApiAssistantRepository implements AssistantRepository {
  const ApiAssistantRepository(this._api);

  /// Le serveur attend l'IA 30 secondes au plus : répondre avant lui ferait
  /// croire à une panne alors que le message est décompté.
  static const Duration _answerTimeout = Duration(seconds: 45);

  final ApiClient _api;

  @override
  Future<AssistantOverview> load() async =>
      _overview(await _api.get('/assistant'));

  @override
  Future<({List<AssistantMessage> messages, AssistantUsage usage})> ask(
    String question,
  ) async {
    final JsonMap json = await _api.postSlow(
      '/assistant/messages',
      <String, dynamic>{'text': question},
      timeout: _answerTimeout,
    );
    return (messages: _messages(json), usage: _usage(json));
  }

  @override
  Future<void> clear() => _api.delete('/assistant/messages');

  @override
  Future<AssistantOverview> setEnabled({required bool enabled}) async =>
      _overview(
        await _api.put('/assistant/settings', <String, dynamic>{
          'enabled': enabled,
        }),
      );

  static AssistantOverview _overview(JsonMap json) {
    final JsonMap todo = json['todo'] as JsonMap;
    final String? month = todo['monthToClose'] as String?;
    return AssistantOverview(
      available: json['available'] as bool,
      enabled: json['enabled'] as bool,
      canEnable: json['canEnable'] as bool,
      usage: _usage(json),
      todo: AssistantTodo(
        hoursToReview: todo['hoursToReview'] as int,
        hoursToAnswer: todo['hoursToAnswer'] as int,
        leaveToReview: todo['leaveToReview'] as int,
        monthToClose: month == null ? null : DateTime.parse('$month-01'),
      ),
      messages: _messages(json),
    );
  }

  static AssistantUsage _usage(JsonMap json) =>
      (used: json['used'] as int, limit: json['limit'] as int?);

  static List<AssistantMessage> _messages(JsonMap json) => <AssistantMessage>[
    for (final JsonMap m in (json['messages'] as List<dynamic>).cast<JsonMap>())
      AssistantMessage(
        id: m['id'] as String,
        mine: m['role'] == 'user',
        text: m['text'] as String,
      ),
  ];
}
