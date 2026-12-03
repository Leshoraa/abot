import 'package:flutter/material.dart';

import 'data/repositories/chat_repository.dart';
import 'data/services/abot_api_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/chat/view_models/chat_view_model.dart';
import 'ui/features/chat/views/chat_screen.dart';

void main() {
  final apiService = AbotApiService();
  final repository = ChatRepository(apiService: apiService);
  final viewModel = ChatViewModel(repository: repository);

  runApp(AbotChatApp(viewModel: viewModel));
}

/* Root widget configuring Soft Material 3 (Material You) themes and UI. */
class AbotChatApp extends StatelessWidget {
  const AbotChatApp({
    super.key,
    required this.viewModel,
  });

  final ChatViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final settings = viewModel.settings;
        return MaterialApp(
          title: 'Abot Chat',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: AppTheme.build(
            palette: settings.palette,
            brightness: Brightness.light,
          ),
          darkTheme: AppTheme.build(
            palette: settings.palette,
            brightness: Brightness.dark,
          ),
          home: ChatScreen(viewModel: viewModel),
        );
      },
    );
  }
}
