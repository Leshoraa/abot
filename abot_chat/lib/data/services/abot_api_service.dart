import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/chat_api_response.dart';

/* Exception thrown when communicating with the abot PHP API fails. */
class AbotApiException implements Exception {
  const AbotApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode != null ? 'AbotApiException($statusCode): $message' : message;
}

/*
 * Stateless HTTP service wrapping abot/index.php.
 *
 * Expected endpoint contract:
 *   GET <endpointUrl>?key=<apiKey>&input=<message>
 */
class AbotApiService {
  AbotApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /* Builds the request Uri while preserving existing path segments. */
  Uri buildRequestUri({
    required String endpointUrl,
    required String apiKey,
    required String input,
  }) {
    final trimmed = endpointUrl.trim();
    if (trimmed.isEmpty) {
      throw const AbotApiException(
        message: 'URL server belum diisi. Atur URL API di Pengaturan.',
      );
    }

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
      throw const AbotApiException(
        message:
            'Format URL server tidak valid. Contoh: http://localhost:8000/index.php',
      );
    }

    final queryParams = Map<String, String>.from(parsed.queryParameters)
      ..['key'] = apiKey.trim()
      ..['input'] = input;

    return parsed.replace(queryParameters: queryParams);
  }

  /* Sends input to the PHP chatbot endpoint and parses its JSON body. */
  Future<ChatApiResponse> sendMessage({
    required String endpointUrl,
    required String apiKey,
    required String input,
  }) async {
    final uri = buildRequestUri(
      endpointUrl: endpointUrl,
      apiKey: apiKey,
      input: input,
    );

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: const {
              HttpHeaders.acceptHeader: 'application/json',
            },
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const AbotApiException(
        message:
            'Koneksi timeout. Pastikan server PHP sedang berjalan dan dapat dijangkau.',
      );
    } on SocketException {
      throw const AbotApiException(
        message:
            'Tidak dapat terhubung ke server PHP. Periksa URL atau pastikan server sedang berjalan.',
      );
    } on http.ClientException catch (e) {
      throw AbotApiException(
        message: 'Gagal mengirim permintaan ke server: ${e.message}',
      );
    }

    ChatApiResponse? parsedBody;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        parsedBody = ChatApiResponse.fromJson(decoded);
      }
    } on FormatException {
      parsedBody = null;
    }

    if (response.statusCode == HttpStatus.ok) {
      if (parsedBody == null || parsedBody.response == null) {
        throw const AbotApiException(
          statusCode: HttpStatus.ok,
          message: 'Respons server tidak memiliki field "response" yang valid.',
        );
      }
      return parsedBody;
    }

    final serverMessage = parsedBody?.message;
    throw AbotApiException(
      statusCode: response.statusCode,
      message: (serverMessage != null && serverMessage.isNotEmpty)
          ? serverMessage
          : 'Server mengembalikan error HTTP ${response.statusCode}.',
    );
  }

  void dispose() {
    _client.close();
  }
}
