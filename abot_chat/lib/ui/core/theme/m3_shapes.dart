import 'package:flutter/material.dart';

/*
 * Material 3 4dp/8dp spacing scale and concentric radius helpers.
 *
 * Outer containers compute corner radius as innerRadius + padding so
 * nested surfaces stay visually concentric.
 */
class M3Spacing {
  M3Spacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static double concentricRadius({
    required double innerRadius,
    required double padding,
  }) =>
      innerRadius + padding;
}

/* Diverse Material 3 & Expressive ShapeBorder primitives used by UI. */
class M3Shapes {
  M3Shapes._();

  /* 8-lobed soft cookie shape for AppBar badge and Lavender swatch. */
  static const StarBorder softCookie = StarBorder(
    points: 8,
    innerRadiusRatio: 0.80,
    pointRounding: 0.62,
    valleyRounding: 0.38,
  );

  /* 4-leaf clover shape for welcome hero emblem and Sage swatch. */
  static const StarBorder clover = StarBorder(
    points: 4,
    innerRadiusRatio: 0.56,
    pointRounding: 0.60,
    valleyRounding: 0.35,
    rotation: 45,
  );

  /* 6-sided rounded hexagon for bot message avatars and Terracotta. */
  static const StarBorder hexagon = StarBorder.polygon(
    sides: 6,
    pointRounding: 0.34,
  );

  /* 4-sided diamond with subtle rounding for list icons and Blue. */
  static const StarBorder diamond = StarBorder.polygon(
    sides: 4,
    pointRounding: 0.22,
    rotation: 0,
  );

  /* Smooth superellipse container shape. */
  static RoundedSuperellipseBorder squircle([double radius = 20]) {
    return RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /* Material 3 D-arch shape for the chat send button. */
  static const RoundedSuperellipseBorder sendArch = RoundedSuperellipseBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(8),
      bottomLeft: Radius.circular(8),
      topRight: Radius.circular(26),
      bottomRight: Radius.circular(26),
    ),
  );

  /* Mirrored D-arch shape for the separated chat input card. */
  static const RoundedSuperellipseBorder composerArch =
      RoundedSuperellipseBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(26),
      bottomLeft: Radius.circular(26),
      topRight: Radius.circular(8),
      bottomRight: Radius.circular(8),
    ),
  );

  /* Asymmetric Material 3 bubble corners with grouped inner spacing. */
  static BorderRadius messageBubbleRadius({
    required bool isUser,
    required bool isFirstInGroup,
    required bool isLastInGroup,
  }) {
    const double outer = 20;
    const double grouped = 8;
    const double tail = 4;

    if (isUser) {
      return BorderRadius.only(
        topLeft: const Radius.circular(outer),
        bottomLeft: const Radius.circular(outer),
        topRight: Radius.circular(isFirstInGroup ? outer : grouped),
        bottomRight: Radius.circular(isLastInGroup ? tail : grouped),
      );
    }

    return BorderRadius.only(
      topRight: const Radius.circular(outer),
      bottomRight: const Radius.circular(outer),
      topLeft: Radius.circular(isFirstInGroup ? outer : grouped),
      bottomLeft: Radius.circular(isLastInGroup ? tail : grouped),
    );
  }
}
