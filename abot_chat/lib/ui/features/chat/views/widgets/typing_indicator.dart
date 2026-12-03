import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/m3_shapes.dart';
import 'bot_avatar.dart';

/* Soft Material 3 typing indicator bubble with 3 bouncing dots. */
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bubbleRadius = M3Shapes.messageBubbleRadius(
      isUser: false,
      isFirstInGroup: true,
      isLastInGroup: true,
    );

    return Padding(
      padding: const EdgeInsets.only(
        top: M3Spacing.sm,
        bottom: M3Spacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const BotAvatar(
            size: 32,
            iconSize: 17,
            shape: M3Shapes.hexagon,
          ),
          const SizedBox(width: M3Spacing.sm),
          Material(
            color: colorScheme.surfaceContainerHigh,
            shape: RoundedRectangleBorder(borderRadius: bubbleRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: M3Spacing.lg,
                vertical: 14,
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      final phase =
                          (_controller.value - index * 0.18) * 2 * math.pi;
                      final wave = (math.sin(phase) + 1) / 2;
                      final offsetY = -3.5 * wave;
                      final alpha = 0.35 + (0.65 * wave);

                      return Padding(
                        padding: EdgeInsets.only(right: index < 2 ? 6 : 0),
                        child: Transform.translate(
                          offset: Offset(0, offsetY),
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: ShapeDecoration(
                              color:
                                  colorScheme.primary.withValues(alpha: alpha),
                              shape: M3Shapes.diamond,
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
