import 'package:flutter/material.dart';

import '../../../../data/repositories/chat_repository.dart';
import '../../../../data/services/abot_api_service.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/chat_message.dart';

/* Structured prompt entry rendered in the Material 3 topic list card. */
class PromptTopic {
  const PromptTopic({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

/* ViewModel managing chat state, API calls, and Material You config. */
class ChatViewModel extends ChangeNotifier {
  ChatViewModel({
    required this._repository,
    AppSettings? initialSettings,
  }) : _settings = initialSettings ??
            AppSettings(
              endpointUrl: AppSettings.defaultEndpointForCurrentPlatform(),
              apiKey: AppSettings.defaultApiKey,
            );

  final ChatRepository _repository;

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  AppSettings _settings;
  AppSettings get settings => _settings;

  bool _isSending = false;
  bool get isSending => _isSending;

  String? _lastError;
  String? get lastError => _lastError;

  static const List<PromptTopic> suggestedTopics = [
    PromptTopic(
      title: 'Apa itu vibe coding?',
      subtitle: 'Pelajari cara kerja ngoding dibantu AI',
      icon: Icons.auto_awesome_outlined,
    ),
    PromptTopic(
      title: 'Cursor atau Copilot lebih bagus?',
      subtitle: 'Bandingkan editor AI-native dan asisten IDE',
      icon: Icons.compare_arrows,
    ),
    PromptTopic(
      title: 'Apa itu Claude Code?',
      subtitle: 'Kenali alur kerja coding berbasis agen AI',
      icon: Icons.terminal,
    ),
  ];

  /* Indonesian quick prompt chips matched against abot/data.json. */
  static const List<String> askSomethingChips = [
    'Halo',
    'Kamu siapa?',
    'Apa itu Cursor?',
    'Tips fokus saat ngoding',
  ];

  /* Sends rawText to the PHP abot API and appends user & bot messages. */
  Future<void> sendMessage(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || _isSending) return;

    final userMessage = _repository.createUserMessage(trimmed);
    _messages.add(userMessage);
    _isSending = true;
    _lastError = null;
    notifyListeners();

    await _requestBotReply(trimmed);
  }

  /* Retries a failed prompt and removes the stale error bubble. */
  Future<void> retryMessage(ChatMessage errorMessage) async {
    final failedInput = errorMessage.failedInput;
    if (failedInput == null || failedInput.trim().isEmpty || _isSending) {
      return;
    }

    _messages.removeWhere((m) => m.id == errorMessage.id);
    _isSending = true;
    _lastError = null;
    notifyListeners();

    await _requestBotReply(failedInput);
  }

  Future<void> _requestBotReply(String input) async {
    try {
      final botMessage = await _repository.fetchBotReply(
        endpointUrl: _settings.endpointUrl,
        apiKey: _settings.apiKey,
        input: input,
      );
      _messages.add(botMessage);
    } on AbotApiException catch (e) {
      _lastError = e.message;
      _messages.add(
        _repository.createErrorMessage(
          errorText: e.message,
          failedInput: input,
        ),
      );
    } catch (_) {
      const fallback =
          'Terjadi kesalahan tak terduga saat menghubungi bot.';
      _lastError = fallback;
      _messages.add(
        _repository.createErrorMessage(
          errorText: fallback,
          failedInput: input,
        ),
      );
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /* Clears all messages from the current chat session. */
  void clearMessages() {
    if (_messages.isEmpty) return;
    _messages.clear();
    _lastError = null;
    notifyListeners();
  }

  /* Updates API settings or Material You appearance preferences. */
  void updateSettings(AppSettings updated) {
    final endpointChanged = updated.endpointUrl != _settings.endpointUrl ||
        updated.apiKey != _settings.apiKey;
    _settings = updated;
    if (endpointChanged) {
      _lastError = null;
    }
    notifyListeners();
  }

  /* Tests connectivity with candidate endpointUrl and apiKey. */
  Future<String> testConnection({
    required String endpointUrl,
    required String apiKey,
  }) async {
    return _repository.testConnection(
      endpointUrl: endpointUrl,
      apiKey: apiKey,
    );
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
