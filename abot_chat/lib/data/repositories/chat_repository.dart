import '../../domain/models/chat_message.dart';
import '../services/abot_api_service.dart';

/* Repository mediating between the Chat UI ViewModel and AbotApiService. */
class ChatRepository {
  ChatRepository({required this._apiService});

  final AbotApiService _apiService;

  int _sequence = 0;

  String _nextId(String prefix) {
    _sequence += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_sequence';
  }

  /* Creates a local user ChatMessage. */
  ChatMessage createUserMessage(String text) {
    return ChatMessage(
      id: _nextId('user'),
      text: text,
      sender: MessageSender.user,
      createdAt: DateTime.now(),
    );
  }

  /* Sends input to the abot API and returns the bot reply ChatMessage. */
  Future<ChatMessage> fetchBotReply({
    required String endpointUrl,
    required String apiKey,
    required String input,
  }) async {
    final result = await _apiService.sendMessage(
      endpointUrl: endpointUrl,
      apiKey: apiKey,
      input: input,
    );

    return ChatMessage(
      id: _nextId('bot'),
      text: result.response ?? '',
      sender: MessageSender.bot,
      createdAt: DateTime.now(),
      serverTimestamp: result.timestamp,
    );
  }

  /* Creates an error ChatMessage preserving failedInput for retry. */
  ChatMessage createErrorMessage({
    required String errorText,
    required String failedInput,
  }) {
    return ChatMessage(
      id: _nextId('err'),
      text: errorText,
      sender: MessageSender.bot,
      createdAt: DateTime.now(),
      isError: true,
      failedInput: failedInput,
    );
  }

  /* Probes the server with a lightweight greeting to verify access. */
  Future<String> testConnection({
    required String endpointUrl,
    required String apiKey,
  }) async {
    final result = await _apiService.sendMessage(
      endpointUrl: endpointUrl,
      apiKey: apiKey,
      input: 'halo',
    );
    return result.response ?? 'OK';
  }

  void dispose() {
    _apiService.dispose();
  }
}
