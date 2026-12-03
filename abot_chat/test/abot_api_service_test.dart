import 'dart:convert';

import 'package:abot_chat/data/services/abot_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AbotApiService', () {
    test('builds request URI with key and input query parameters', () {
      final service = AbotApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      final uri = service.buildRequestUri(
        endpointUrl: 'http://localhost:8000/index.php',
        apiKey: 'qna-st407',
        input: 'apa itu vibe coding',
      );

      expect(uri.scheme, 'http');
      expect(uri.host, 'localhost');
      expect(uri.port, 8000);
      expect(uri.path, '/index.php');
      expect(uri.queryParameters['key'], 'qna-st407');
      expect(uri.queryParameters['input'], 'apa itu vibe coding');
    });

    test('parses valid 200 response from abot PHP backend', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.queryParameters['key'], 'qna-st407');
        expect(request.url.queryParameters['input'], 'halo');

        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-03 17:30:00',
            'message': 'OK',
            'input': 'halo',
            'response': 'Halo! Ada yang bisa aku bantu?',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = AbotApiService(client: mockClient);
      final result = await service.sendMessage(
        endpointUrl: 'http://localhost:8000/index.php',
        apiKey: 'qna-st407',
        input: 'halo',
      );

      expect(result.message, 'OK');
      expect(result.input, 'halo');
      expect(result.response, 'Halo! Ada yang bisa aku bantu?');
    });

    test('throws AbotApiException with server message on 401 invalid API key',
        () async {
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-03 17:30:00',
            'message': 'API Key is not valid.',
            'input': null,
            'response': null,
          }),
          401,
        );
      });

      final service = AbotApiService(client: mockClient);

      expect(
        () => service.sendMessage(
          endpointUrl: 'http://localhost:8000/index.php',
          apiKey: 'wrong-key',
          input: 'halo',
        ),
        throwsA(
          isA<AbotApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'API Key is not valid.'),
        ),
      );
    });

    test('throws AbotApiException for invalid endpoint URL', () async {
      final service = AbotApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => service.sendMessage(
          endpointUrl: 'not-a-valid-url',
          apiKey: 'qna-st407',
          input: 'halo',
        ),
        throwsA(isA<AbotApiException>()),
      );
    });
  });
}
