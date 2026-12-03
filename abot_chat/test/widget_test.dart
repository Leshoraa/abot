import 'dart:convert';

import 'package:abot_chat/data/repositories/chat_repository.dart';
import 'package:abot_chat/data/services/abot_api_service.dart';
import 'package:abot_chat/domain/models/app_settings.dart';
import 'package:abot_chat/main.dart';
import 'package:abot_chat/ui/features/chat/view_models/chat_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ChatViewModel _createTestViewModel(MockClient client) {
  return ChatViewModel(
    repository: ChatRepository(
      apiService: AbotApiService(client: client),
    ),
    initialSettings: const AppSettings(
      endpointUrl: 'http://localhost:8000/index.php',
      apiKey: AppSettings.defaultApiKey,
    ),
  );
}

void main() {
  testWidgets('renders Indonesian welcome state and sends message for bot reply',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      final input = request.url.queryParameters['input'];
      return http.Response(
        jsonEncode({
          'timestamp': '2026-12-03 17:30:00',
          'message': 'OK',
          'input': input,
          'response': 'Halo, senang bertemu denganmu.',
        }),
        200,
      );
    });

    final viewModel = _createTestViewModel(mockClient);

    await tester.pumpWidget(AbotChatApp(viewModel: viewModel));

    expect(find.text('Hai, aku Abot'), findsOneWidget);
    expect(find.text('Topik pilihan'), findsOneWidget);
    expect(find.text('Tanyakan sesuatu'), findsOneWidget);
    expect(find.text('Halo'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    await tester.enterText(find.byType(TextField), 'halo');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(find.text('halo'), findsOneWidget);
    expect(find.text('Halo, senang bertemu denganmu.'), findsOneWidget);
    expect(find.text('Asisten Tanya Jawab PHP'), findsOneWidget);
  });

  testWidgets('shows error bubble with Coba lagi button and recovers on tap',
      (WidgetTester tester) async {
    var shouldFail = true;
    final mockClient = MockClient((request) async {
      if (shouldFail) {
        return http.Response(
          jsonEncode({
            'timestamp': '2026-12-03 17:30:00',
            'message': 'API Key is not valid.',
            'input': null,
            'response': null,
          }),
          401,
        );
      }

      return http.Response(
        jsonEncode({
          'timestamp': '2026-12-03 17:30:01',
          'message': 'OK',
          'input': request.url.queryParameters['input'],
          'response': 'Hai!',
        }),
        200,
      );
    });

    final viewModel = _createTestViewModel(mockClient);

    await tester.pumpWidget(AbotChatApp(viewModel: viewModel));

    await tester.ensureVisible(find.text('Halo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Halo'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal terhubung'), findsOneWidget);
    expect(find.text('API Key is not valid.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Hai!'), findsOneWidget);
    expect(find.text('Gagal terhubung'), findsNothing);
  });

  testWidgets('opens Pengaturan sheet and switches palette',
      (WidgetTester tester) async {
    final viewModel = _createTestViewModel(
      MockClient((_) async => http.Response('{}', 200)),
    );

    await tester.pumpWidget(AbotChatApp(viewModel: viewModel));

    await tester.tap(find.byTooltip('Pengaturan & API'));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(viewModel.settings.palette, SoftPalette.sage);
    expect(find.text('Preset Server'), findsOneWidget);

    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Simpan')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Tes Koneksi')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(SegmentedButton<ThemeMode>)).height,
      greaterThanOrEqualTo(48),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    await tester.ensureVisible(find.text('Violet'));
    await tester.tap(find.text('Violet'));
    await tester.pumpAndSettle();

    expect(viewModel.settings.palette, SoftPalette.violet);
  });

  testWidgets('clear dialog requires Saya mengerti checkbox before deleting',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'timestamp': '2026-12-03 17:30:00',
          'message': 'OK',
          'input': request.url.queryParameters['input'],
          'response': 'Hai!',
        }),
        200,
      );
    });

    final viewModel = _createTestViewModel(mockClient);
    await tester.pumpWidget(AbotChatApp(viewModel: viewModel));

    await tester.enterText(find.byType(TextField), 'halo');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bersihkan chat'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus percakapan?'), findsOneWidget);
    expect(find.text('Saya mengerti'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    final deleteFinder = find.widgetWithText(TextButton, 'Hapus');
    expect(tester.widget<TextButton>(deleteFinder).onPressed, isNull);

    await tester.tap(find.text('Saya mengerti'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextButton>(deleteFinder).onPressed, isNotNull);
    await tester.tap(deleteFinder);
    await tester.pumpAndSettle();

    expect(find.text('Hai, aku Abot'), findsOneWidget);
  });
}
