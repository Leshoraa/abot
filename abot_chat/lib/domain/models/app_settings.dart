import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/*
 * Sample seed palettes sourced from the local MaterialKolor project
 * (SampleSeed.kt and builder ThemeDocument.Default).
 */
enum SoftPalette {
  violet(
    label: 'Violet',
    seedColor: Color(0xFF6750A4),
    variant: DynamicSchemeVariant.tonalSpot,
  ),
  blue(
    label: 'Biru',
    seedColor: Color(0xFF0078D4),
    variant: DynamicSchemeVariant.tonalSpot,
  ),
  sage(
    label: 'Sage',
    seedColor: Color(0xFF437F3F),
    variant: DynamicSchemeVariant.tonalSpot,
  ),
  terracotta(
    label: 'Terakota',
    seedColor: Color(0xFFD9653B),
    variant: DynamicSchemeVariant.tonalSpot,
  ),
  amber(
    label: 'Amber',
    seedColor: Color(0xFFF0A202),
    variant: DynamicSchemeVariant.tonalSpot,
  );

  const SoftPalette({
    required this.label,
    required this.seedColor,
    required this.variant,
  });

  final String label;
  final Color seedColor;
  final DynamicSchemeVariant variant;
}

/* Preset endpoint configurations for common local PHP dev setups. */
class EndpointPreset {
  const EndpointPreset({
    required this.label,
    required this.url,
    required this.description,
  });

  final String label;
  final String url;
  final String description;
}

/* Immutable settings for API connection and Material You theme. */
class AppSettings {
  const AppSettings({
    required this.endpointUrl,
    required this.apiKey,
    this.themeMode = ThemeMode.system,
    this.palette = SoftPalette.sage,
  });

  static const String defaultApiKey = 'qna-st407';

  /*
   * Picks the host loopback URL for the active target platform.
   *
   * Android emulators map host loopback to 10.0.2.2 because localhost
   * inside the emulator refers to the virtual device itself.
   */
  static String defaultEndpointForCurrentPlatform() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/index.php';
    }
    return 'http://localhost:8000/index.php';
  }

  static const List<EndpointPreset> presets = [
    EndpointPreset(
      label: 'Desktop / Web',
      url: 'http://localhost:8000/index.php',
      description: 'php -S localhost:8000 di folder abot',
    ),
    EndpointPreset(
      label: 'Emulator Android',
      url: 'http://10.0.2.2:8000/index.php',
      description: 'Host localhost dari emulator Android',
    ),
    EndpointPreset(
      label: 'XAMPP / Apache',
      url: 'http://localhost/abot/index.php',
      description: 'htdocs/abot lewat Apache lokal',
    ),
  ];

  final String endpointUrl;
  final String apiKey;
  final ThemeMode themeMode;
  final SoftPalette palette;

  AppSettings copyWith({
    String? endpointUrl,
    String? apiKey,
    ThemeMode? themeMode,
    SoftPalette? palette,
  }) {
    return AppSettings(
      endpointUrl: endpointUrl ?? this.endpointUrl,
      apiKey: apiKey ?? this.apiKey,
      themeMode: themeMode ?? this.themeMode,
      palette: palette ?? this.palette,
    );
  }
}
