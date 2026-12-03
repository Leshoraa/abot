import 'package:flutter/material.dart';

import '../../../../core/theme/m3_shapes.dart';

/* Horizontal Material 3 chip strip shown above the message composer. */
class QuickSuggestions extends StatelessWidget {
  const QuickSuggestions({
    super.key,
    required this.prompts,
    required this.onSelectPrompt,
    this.enabled = true,
  });

  final List<String> prompts;
  final ValueChanged<String> onSelectPrompt;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: M3Spacing.lg),
        itemCount: prompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: M3Spacing.sm),
        itemBuilder: (context, index) {
          final prompt = prompts[index];
          return ActionChip(
            label: Text(prompt),
            onPressed: enabled ? () => onSelectPrompt(prompt) : null,
          );
        },
      ),
    );
  }
}
