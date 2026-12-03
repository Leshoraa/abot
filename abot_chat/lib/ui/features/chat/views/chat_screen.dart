import 'package:flutter/material.dart';

import '../../../../domain/models/chat_message.dart';
import '../../../core/theme/m3_shapes.dart';
import '../view_models/chat_view_model.dart';
import 'widgets/bot_avatar.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/empty_chat_view.dart';
import 'widgets/quick_suggestions.dart';
import 'widgets/settings_sheet.dart';
import 'widgets/typing_indicator.dart';

/* Main Soft Material 3 Chat screen connected to the PHP abot API. */
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.viewModel,
  });

  final ChatViewModel viewModel;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  int _lastObservedCount = 0;
  bool _lastObservedSending = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_onViewModelChanged);
      widget.viewModel.addListener(_onViewModelChanged);
    }
  }

  void _onViewModelChanged() {
    final currentCount = widget.viewModel.messages.length;
    final currentSending = widget.viewModel.isSending;
    if (currentCount != _lastObservedCount ||
        currentSending != _lastObservedSending) {
      _lastObservedCount = currentCount;
      _lastObservedSending = currentSending;
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(viewModel: widget.viewModel),
    );
  }

  Future<void> _confirmClearChat() async {
    var understood = false;
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            icon: const Icon(Icons.delete_outline),
            title: const Text('Hapus percakapan?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Semua pesan dalam sesi ini akan dihapus dan tidak dapat dibatalkan.',
                ),
                const SizedBox(height: M3Spacing.lg),
                InkWell(
                  borderRadius: BorderRadius.circular(M3Spacing.sm),
                  onTap: () {
                    setDialogState(() => understood = !understood);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Checkbox(
                          value: understood,
                          onChanged: (value) {
                            setDialogState(
                              () => understood = value ?? false,
                            );
                          },
                        ),
                        const SizedBox(width: M3Spacing.sm),
                        const Expanded(child: Text('Saya mengerti')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: understood
                    ? () => Navigator.of(context).pop(true)
                    : null,
                child: const Text('Hapus'),
              ),
            ],
          );
        },
      ),
    );

    if (shouldClear == true) {
      widget.viewModel.clearMessages();
    }
  }

  bool _isSameGroup(ChatMessage a, ChatMessage b) {
    return a.sender == b.sender && !a.isError && !b.isError;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final messages = widget.viewModel.messages;
        final isSending = widget.viewModel.isSending;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            titleSpacing: M3Spacing.lg,
            title: Row(
              children: [
                const BotAvatar(
                  size: 40,
                  iconSize: 20,
                  shape: M3Shapes.softCookie,
                ),
                const SizedBox(width: M3Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Abot',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        isSending ? 'Mengetik...' : 'Asisten Tanya Jawab PHP',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (messages.isNotEmpty)
                IconButton(
                  tooltip: 'Bersihkan chat',
                  onPressed: _confirmClearChat,
                  icon: const Icon(Icons.delete_outline),
                ),
              Padding(
                padding: const EdgeInsets.only(right: M3Spacing.md),
                child: IconButton.filledTonal(
                  tooltip: 'Pengaturan & API',
                  onPressed: _openSettings,
                  icon: const Icon(Icons.tune),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  children: [
                    Expanded(
                      child: messages.isEmpty && !isSending
                          ? EmptyChatView(
                              topics: ChatViewModel.suggestedTopics,
                              chips: ChatViewModel.askSomethingChips,
                              onSelectPrompt: widget.viewModel.sendMessage,
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: M3Spacing.lg,
                                vertical: M3Spacing.md,
                              ),
                              itemCount:
                                  messages.length + (isSending ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == messages.length) {
                                  return const TypingIndicator();
                                }

                                final current = messages[index];
                                final prev =
                                    index > 0 ? messages[index - 1] : null;
                                final next = index + 1 < messages.length
                                    ? messages[index + 1]
                                    : null;

                                final isFirstInGroup = prev == null ||
                                    !_isSameGroup(prev, current);
                                final isLastInGroup = next == null ||
                                    !_isSameGroup(current, next);

                                return ChatBubble(
                                  key: ValueKey(current.id),
                                  message: current,
                                  isFirstInGroup: isFirstInGroup,
                                  isLastInGroup: isLastInGroup,
                                  onRetry: current.isError
                                      ? () => widget.viewModel
                                          .retryMessage(current)
                                      : null,
                                );
                              },
                            ),
                    ),
                    if (messages.isNotEmpty) ...[
                      Divider(
                        height: 1,
                        thickness: 1,
                        color:
                            colorScheme.outlineVariant.withValues(alpha: 0.25),
                      ),
                      const SizedBox(height: M3Spacing.sm),
                      QuickSuggestions(
                        prompts: ChatViewModel.askSomethingChips,
                        onSelectPrompt: widget.viewModel.sendMessage,
                        enabled: !isSending,
                      ),
                    ],
                    ChatInputBar(
                      onSend: widget.viewModel.sendMessage,
                      isSending: isSending,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
