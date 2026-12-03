import 'package:flutter/material.dart';

import '../../../domain/models/app_settings.dart';
import 'm3_shapes.dart';

/* Builds Soft Material 3 (Material You) light and dark ThemeData. */
class AppTheme {
  AppTheme._();

  static ThemeData build({
    required SoftPalette palette,
    required Brightness brightness,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: brightness,
      dynamicSchemeVariant: palette.variant,
    );

    final chipShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(M3Spacing.sm),
    );
    final mediumShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(M3Spacing.md),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surfaceContainerLow,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        shape: M3Shapes.squircle(M3Spacing.xl),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: chipShape,
        side: BorderSide(color: colorScheme.outline),
        backgroundColor: Colors.transparent,
        selectedColor: colorScheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(
          horizontal: M3Spacing.md,
          vertical: M3Spacing.xs,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: M3Spacing.lg,
            vertical: M3Spacing.md,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: controlShape,
          minimumSize: const Size(64, 48),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: controlShape,
          minimumSize: const Size(48, 48),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: mediumShape,
          minimumSize: const Size(48, 48),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: M3Shapes.squircle(28),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        shape: M3Shapes.squircle(M3Spacing.lg),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
