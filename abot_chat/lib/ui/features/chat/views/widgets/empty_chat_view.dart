import 'package:flutter/material.dart';

import '../../../../core/theme/m3_shapes.dart';
import '../../view_models/chat_view_model.dart';
import 'bot_avatar.dart';

/* Balanced Material 3 welcome view using Card, ListTile, and Chips. */
class EmptyChatView extends StatelessWidget {
  const EmptyChatView({
    super.key,
    required this.topics,
    required this.chips,
    required this.onSelectPrompt,
  });

  final List<PromptTopic> topics;
  final List<String> chips;
  final ValueChanged<String> onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    const double itemRadius = M3Spacing.lg;
    const double cardPadding = M3Spacing.md;
    final double cardRadius = M3Spacing.concentricRadius(
      innerRadius: itemRadius,
      padding: cardPadding,
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: M3Spacing.lg,
          vertical: M3Spacing.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BotAvatar(
                    size: 60,
                    iconSize: 28,
                    shape: M3Shapes.clover,
                  ),
                  const SizedBox(width: M3Spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hai, aku Abot',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: M3Spacing.xs),
                        Text(
                          'Asisten tanya jawab sederhana yang terhubung ke backend PHP.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: M3Spacing.xl),
              Text(
                'Topik pilihan',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: M3Spacing.md),
              Card.filled(
                color: colorScheme.surfaceContainerLow,
                shape: M3Shapes.squircle(cardRadius),
                child: Padding(
                  padding: const EdgeInsets.all(cardPadding),
                  child: Column(
                    children: List.generate(topics.length, (index) {
                      final topic = topics[index];
                      return Column(
                        children: [
                          ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(itemRadius),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: M3Spacing.md,
                              vertical: M3Spacing.xs,
                            ),
                            leading: Material(
                              color: colorScheme.secondaryContainer,
                              shape: M3Shapes.diamond,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  topic.icon,
                                  size: 20,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                            title: Text(
                              topic.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                topic.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            onTap: () => onSelectPrompt(topic.title),
                          ),
                          if (index < topics.length - 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: M3Spacing.xs,
                              ),
                              child: Divider(
                                height: 1,
                                indent: 68,
                                endIndent: M3Spacing.md,
                                color: colorScheme.outlineVariant
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: M3Spacing.xl),
              Card.outlined(
                color: Colors.transparent,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(
                    M3Spacing.concentricRadius(
                      innerRadius: M3Spacing.sm,
                      padding: M3Spacing.lg,
                    ),
                  ),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(M3Spacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tanyakan sesuatu',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: M3Spacing.md),
                        Wrap(
                          spacing: M3Spacing.sm,
                          runSpacing: M3Spacing.sm,
                          children: chips.map((prompt) {
                            return ActionChip(
                              label: Text(prompt),
                              onPressed: () => onSelectPrompt(prompt),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
