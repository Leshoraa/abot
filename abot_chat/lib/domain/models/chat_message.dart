/* Origin of a message in the conversation timeline. */
enum MessageSender {
  user,
  bot,
}

/* Immutable domain model representing a single chat message. */
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.createdAt,
    this.serverTimestamp,
    this.isError = false,
    this.failedInput,
  });

  final String id;
  final String text;
  final MessageSender sender;
  final DateTime createdAt;
  final String? serverTimestamp;
  final bool isError;

  /* Original user input stored on error bubbles for one-tap retry. */
  final String? failedInput;
}
