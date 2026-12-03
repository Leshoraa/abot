import 'package:flutter/material.dart';

import '../../../../core/theme/m3_shapes.dart';

/* Expressive Material 3 emblem rendered with configurable ShapeBorder. */
class BotAvatar extends StatelessWidget {
  const BotAvatar({
    super.key,
    this.size = 34,
    this.iconSize = 18,
    this.shape = M3Shapes.hexagon,
    this.icon = Icons.auto_awesome_outlined,
  });

  final double size;
  final double iconSize;
  final ShapeBorder shape;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.tertiaryContainer,
      shape: shape,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: iconSize,
          color: colorScheme.onTertiaryContainer,
        ),
      ),
    );
  }
}
