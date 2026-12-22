import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/features/assistant/data/unconfigured_assistant_repository.dart';
import 'package:jobely/features/assistant/domain/assistant_repository.dart';

final Provider<AssistantRepository> assistantRepositoryProvider =
    Provider<AssistantRepository>(
      (Ref ref) => const UnconfiguredAssistantRepository(),
    );

enum ChatAuthor { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.author,
    required this.text,
    this.isError = false,
  });

  final ChatAuthor author;
  final String text;
  final bool isError;
}

class ChatState {
  const ChatState({
    this.messages = const <ChatMessage>[],
    this.isLoading = false,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
}

class AssistantChat extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<void> send(
    String question,
    String Function(Object error) onError,
  ) async {
    state = ChatState(
      messages: <ChatMessage>[
        ...state.messages,
        ChatMessage(author: ChatAuthor.user, text: question),
      ],
      isLoading: true,
    );
    try {
      final AssistantAnswer answer = await ref
          .read(assistantRepositoryProvider)
          .ask(question);
      state = ChatState(
        messages: <ChatMessage>[
          ...state.messages,
          ChatMessage(author: ChatAuthor.assistant, text: answer.text),
        ],
      );
    } catch (error) {
      state = ChatState(
        messages: <ChatMessage>[
          ...state.messages,
          ChatMessage(
            author: ChatAuthor.assistant,
            text: onError(error),
            isError: true,
          ),
        ],
      );
    }
  }
}

final NotifierProvider<AssistantChat, ChatState> assistantChatProvider =
    NotifierProvider.autoDispose<AssistantChat, ChatState>(AssistantChat.new);
