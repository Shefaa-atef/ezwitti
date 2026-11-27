// AI-assisted change: Holds the conversation and the sending state; turns failures into short notices instead of crashing the chat.
import 'package:ezwitti/repository/remote/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_repository.dart';
import '../domain/models/chat_message.dart';
import '../providers/assistant_providers.dart';

class AssistantState {
  const AssistantState({this.messages = const [], this.sending = false});
  final List<ChatMessage> messages;
  final bool sending;
}

class AssistantVm extends Notifier<AssistantState> {
  @override
  AssistantState build() => const AssistantState();

  Future<void> send(String text, AssistantKnowledge knowledge) async {
    final question = text.trim();
    if (question.isEmpty || state.sending) return;
    final history = [
      ...state.messages,
      ChatMessage(role: ChatRole.user, text: question),
    ];
    state = AssistantState(messages: history, sending: true);
    ChatMessage answer;
    try {
      final reply = await ref
          .read(assistantRepositoryProvider)
          .reply(history, knowledge);
      answer = ChatMessage(role: ChatRole.assistant, text: reply);
    } on ApiException catch (error) {
      final strings = knowledge.strings;
      answer = ChatMessage(
        role: ChatRole.assistant,
        failed: true,
        text: switch (error.code) {
          'assistantBusy' || 'tooManyRequests' => strings.busy,
          'offline' => strings.offline,
          _ => strings.failed,
        },
      );
    } catch (_) {
      answer = ChatMessage(
        role: ChatRole.assistant,
        failed: true,
        text: knowledge.strings.failed,
      );
    }
    state = AssistantState(messages: [...history, answer]);
  }

  void clear() => state = const AssistantState();
}
