/* Raw JSON payload returned by the abot/index.php endpoint. */
class ChatApiResponse {
  const ChatApiResponse({
    required this.timestamp,
    required this.message,
    this.input,
    this.response,
  });

  final String timestamp;
  final String message;
  final String? input;
  final String? response;

  factory ChatApiResponse.fromJson(Map<String, dynamic> json) {
    return ChatApiResponse(
      timestamp: (json['timestamp'] ?? '') as String,
      message: (json['message'] ?? '') as String,
      input: json['input'] as String?,
      response: json['response'] as String?,
    );
  }
}
