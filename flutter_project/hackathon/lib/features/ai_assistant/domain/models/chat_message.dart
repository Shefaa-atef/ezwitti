// AI-assisted change: One chat bubble in the hackathon assistant: who said it, the text, and whether it reports a failure.
enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.failed = false,
  });
  final ChatRole role;
  final String text;

  /// A notice such as "busy" or "offline" rather than a real answer; never
  /// sent back to Gemini as conversation history.
  final bool failed;

  Map<String, String> toJson() => {
    'role': role == ChatRole.user ? 'user' : 'assistant',
    'text': text,
  };
}
