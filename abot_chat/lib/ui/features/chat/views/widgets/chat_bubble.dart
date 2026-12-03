import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../domain/models/chat_message.dart';
import '../../../../core/theme/m3_shapes.dart';
import 'bot_avatar.dart';

/* Soft Material 3 chat bubble with asymmetric corners and grouping. */
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.isFirstInGroup,
    required this.isLastInGroup,
    this.onRetry,
  });

  final ChatMessage message;
  final bool isFirstInGroup;
  final bool isLastInGroup;
  final VoidCallback? onRetry;

  String _formatTime(DateTime time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _copyText(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Pesan disalin ke clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isUser = message.sender == MessageSender.user;
    final isError = message.isError;

    final Color backgroundColor;
    final Color foregroundColor;

    if (isUser) {
      backgroundColor = colorScheme.primaryContainer;
      foregroundColor = colorScheme.onPrimaryContainer;
    } else if (isError) {
      backgroundColor = colorScheme.errorContainer;
      foregroundColor = colorScheme.onErrorContainer;
    } else {
      backgroundColor = colorScheme.surfaceContainerHigh;
      foregroundColor = colorScheme.onSurface;
    }

    final borderRadius = M3Shapes.messageBubbleRadius(
      isUser: isUser,
      isFirstInGroup: isFirstInGroup,
      isLastInGroup: isLastInGroup,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(
          top: isFirstInGroup ? M3Spacing.sm : M3Spacing.xs,
          bottom: isLastInGroup ? M3Spacing.xs : 0,
        ),
        child: Row(
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser) ...[
              SizedBox(
                width: 34,
                child: isLastInGroup
                    ? const BotAvatar(
                        size: 32,
                        iconSize: 17,
                        shape: M3Shapes.hexagon,
                      )
                    : null,
              ),
              const SizedBox(width: M3Spacing.sm),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                ),
                child: Material(
                  color: backgroundColor,
                  shape: RoundedRectangleBorder(borderRadius: borderRadius),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onLongPress: () => _copyText(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: M3Spacing.lg,
                        vertical: M3Spacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isError) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wifi_off,
                                  size: 16,
                                  color: foregroundColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Gagal terhubung',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: foregroundColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                          SelectableText(
                            message.text,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: foregroundColor,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(message.createdAt),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: foregroundColor.withValues(alpha: 0.65),
                                ),
                              ),
                              if (isError && onRetry != null) ...[
                                const SizedBox(width: M3Spacing.md),
                                FilledButton.tonalIcon(
                                  onPressed: onRetry,
                                  style: FilledButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: M3Spacing.md,
                                      vertical: M3Spacing.xs,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    backgroundColor: colorScheme.surface
                                        .withValues(alpha: 0.72),
                                    foregroundColor:
                                        colorScheme.onErrorContainer,
                                  ),
                                  icon: const Icon(
                                    Icons.refresh,
                                    size: 15,
                                  ),
                                  label: const Text('Coba lagi'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
