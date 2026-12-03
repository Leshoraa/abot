import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:abot_chat/data/repositories/chat_repository.dart';
import 'package:abot_chat/data/services/abot_api_service.dart';
import 'package:abot_chat/domain/models/app_settings.dart';
import 'package:abot_chat/main.dart';
import 'package:abot_chat/ui/features/chat/view_models/chat_view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<void> _loadSdkFonts() async {
  final flutterBin = Platform.environment['FLUTTER_ROOT'] ??
      '/home/fioren/.local/share/flutter';
  final fontDir = '$flutterBin/bin/cache/artifacts/material_fonts';

  final materialIcons = FontLoader('MaterialIcons');
  final iconsBytes =
      await File('$fontDir/MaterialIcons-Regular.otf').readAsBytes();
  materialIcons.addFont(Future.value(ByteData.sublistView(iconsBytes)));
  await materialIcons.load();

  final roboto = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final bytes = await File('$fontDir/$name').readAsBytes();
    roboto.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String filename,
) async {
  final boundary = boundaryKey.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final outFile = File('../screenshots/$filename');
  await outFile.parent.create(recursive: true);
  await outFile.writeAsBytes(byteData!.buffer.asUint8List());
}

Widget _wrapPhoneFrame(
  GlobalKey key,
  ChatViewModel viewModel,
  Brightness brightness,
) {
  return RepaintBoundary(
    key: key,
    child: AbotChatApp(
      viewModel: viewModel,
    ),
  );
}

void main() {
  testWidgets('generate phone screenshots for README', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.runAsync(_loadSdkFonts);

    const phoneSize = Size(412, 915);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = phoneSize * 2.0;
    addTearDown(tester.view.reset);

    final mockClient = MockClient((request) async {
      final input = (request.url.queryParameters['input'] ?? '').toLowerCase();
      final reply = switch (input) {
        'halo' => 'Halo! Ada yang bisa aku bantu?',
        'apa itu vibe coding?' =>
          'Vibe coding itu gaya ngoding dengan mengandalkan AI untuk bantu menulis dan mengembangkan kode, sambil kamu fokus ke ide dan arah besarnya.',
        _ => 'Cursor mirip VS Code tapi dengan fitur AI yang terintegrasi untuk chat, autocomplete, dan refactor kode.',
      };
      return http.Response(
        jsonEncode({
          'timestamp': '2026-12-03 18:45:00',
          'message': 'OK',
          'input': request.url.queryParameters['input'],
          'response': reply,
        }),
        200,
      );
    });

    final viewModel = ChatViewModel(
      repository: ChatRepository(
        apiService: AbotApiService(client: mockClient),
      ),
      initialSettings: const AppSettings(
        endpointUrl: 'http://localhost:8000/index.php',
        apiKey: AppSettings.defaultApiKey,
        themeMode: ThemeMode.dark,
        palette: SoftPalette.sage,
      ),
    );

    final key = GlobalKey();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: phoneSize),
        child: Theme(
          data: ThemeData(fontFamily: 'Roboto'),
          child: _wrapPhoneFrame(key, viewModel, Brightness.dark),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Welcome screen (Dark, Sage)
    await tester.runAsync(() => _capture(tester, key, 'welcome.png'));

    // 2. Settings Bottom Sheet (Dark, Sage)
    await tester.tap(find.byTooltip('Pengaturan & API'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => _capture(tester, key, 'settings.png'));

    // Close bottom sheet
    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();

    // 3. Active Chat conversation (Dark, Sage)
    await tester.tap(find.text('Halo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Apa itu vibe coding?');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Apa itu Cursor?');
    await tester.pumpAndSettle();
    await tester.runAsync(() => _capture(tester, key, 'chat.png'));

    // 4. Clear conversation confirmation dialog
    await tester.tap(find.byTooltip('Bersihkan chat'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => _capture(tester, key, 'dialog.png'));

    // Dismiss dialog and switch to Light mode for light chat preview
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    viewModel.updateSettings(
      viewModel.settings.copyWith(themeMode: ThemeMode.light),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() => _capture(tester, key, 'chat-light.png'));
    debugDefaultTargetPlatformOverride = null;
  });
}
