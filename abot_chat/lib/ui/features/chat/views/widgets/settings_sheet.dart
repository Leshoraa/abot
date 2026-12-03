import 'package:flutter/material.dart';

import '../../../../../data/services/abot_api_service.dart';
import '../../../../../domain/models/app_settings.dart';
import '../../../../core/theme/m3_shapes.dart';
import '../../view_models/chat_view_model.dart';

/* Material 3 Settings sheet with grouped cards, DropdownMenu, and footer. */
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({
    super.key,
    required this.viewModel,
  });

  final ChatViewModel viewModel;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  static const String _customPresetValue = '__custom__';

  late final TextEditingController _urlController;
  late final TextEditingController _keyController;
  late final TextEditingController _presetController;
  late ThemeMode _themeMode;
  late SoftPalette _palette;

  bool _obscureKey = true;
  bool _isTesting = false;
  String? _testMessage;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    final current = widget.viewModel.settings;
    _urlController = TextEditingController(text: current.endpointUrl);
    _keyController = TextEditingController(text: current.apiKey);
    _presetController = TextEditingController(
      text: _presetLabelForUrl(current.endpointUrl),
    );
    _themeMode = current.themeMode;
    _palette = current.palette;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    _presetController.dispose();
    super.dispose();
  }

  String _presetLabelForUrl(String url) {
    final trimmed = url.trim();
    for (final preset in AppSettings.presets) {
      if (preset.url == trimmed) return preset.label;
    }
    return 'URL Kustom';
  }

  String _presetValueForUrl(String url) {
    final trimmed = url.trim();
    for (final preset in AppSettings.presets) {
      if (preset.url == trimmed) return preset.url;
    }
    return _customPresetValue;
  }

  OutlinedBorder _swatchShape(SoftPalette palette) {
    return switch (palette) {
      SoftPalette.violet => M3Shapes.softCookie,
      SoftPalette.blue => M3Shapes.diamond,
      SoftPalette.sage => M3Shapes.clover,
      SoftPalette.terracotta => M3Shapes.hexagon,
      SoftPalette.amber => M3Shapes.squircle(14),
    };
  }

  void _applyAppearanceOnly({
    ThemeMode? themeMode,
    SoftPalette? palette,
  }) {
    setState(() {
      if (themeMode != null) _themeMode = themeMode;
      if (palette != null) _palette = palette;
    });
    widget.viewModel.updateSettings(
      widget.viewModel.settings.copyWith(
        themeMode: _themeMode,
        palette: _palette,
      ),
    );
  }

  void _onUrlEdited(String value) {
    final nextLabel = _presetLabelForUrl(value);
    if (_presetController.text != nextLabel) {
      _presetController.text = nextLabel;
    }
    setState(() {});
  }

  Future<void> _runConnectionTest() async {
    setState(() {
      _isTesting = true;
      _testMessage = null;
      _testSuccess = null;
    });

    try {
      final reply = await widget.viewModel.testConnection(
        endpointUrl: _urlController.text.trim(),
        apiKey: _keyController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _testSuccess = true;
        _testMessage = 'Terhubung! Balasan: "$reply"';
      });
    } on AbotApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _testSuccess = false;
        _testMessage = e.message;
      });
    } finally {
      if (mounted) {
        setState(() => _isTesting = false);
      }
    }
  }

  void _saveAndClose() {
    widget.viewModel.updateSettings(
      widget.viewModel.settings.copyWith(
        endpointUrl: _urlController.text.trim(),
        apiKey: _keyController.text.trim(),
        themeMode: _themeMode,
        palette: _palette,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        M3Spacing.lg,
        0,
        M3Spacing.lg,
        M3Spacing.xl + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: M3Spacing.xs),
            child: Text(
              'Pengaturan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: M3Spacing.lg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Card.filled(
                    color: colorScheme.surfaceContainerHigh,
                    shape: M3Shapes.squircle(M3Spacing.xl),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.palette_outlined,
                                size: 22,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: M3Spacing.md),
                              Expanded(
                                child: Text(
                                  'Tampilan',
                                  style:
                                      theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                _palette.label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: M3Spacing.lg),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  icon: Icon(Icons.brightness_auto),
                                  label: Text('Sistem'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  icon: Icon(Icons.light_mode_outlined),
                                  label: Text('Terang'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  icon: Icon(Icons.dark_mode_outlined),
                                  label: Text('Gelap'),
                                ),
                              ],
                              selected: {_themeMode},
                              onSelectionChanged: (selected) {
                                _applyAppearanceOnly(themeMode: selected.first);
                              },
                            ),
                          ),
                          const SizedBox(height: M3Spacing.xl),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: SoftPalette.values.map((palette) {
                              final isSelected = palette == _palette;
                              final swatchScheme = ColorScheme.fromSeed(
                                seedColor: palette.seedColor,
                                brightness: theme.brightness,
                                dynamicSchemeVariant: palette.variant,
                              );
                              final shape = _swatchShape(palette);

                              return Expanded(
                                child: Tooltip(
                                  message: palette.label,
                                  child: InkWell(
                                    borderRadius:
                                        BorderRadius.circular(M3Spacing.lg),
                                    onTap: () =>
                                        _applyAppearanceOnly(palette: palette),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: M3Spacing.xs,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            width: 48,
                                            height: 48,
                                            decoration: ShapeDecoration(
                                              color:
                                                  swatchScheme.primaryContainer,
                                              shape: shape.copyWith(
                                                side: isSelected
                                                    ? BorderSide(
                                                        color: swatchScheme
                                                            .primary,
                                                        width: 2.2,
                                                      )
                                                    : BorderSide(
                                                        color: colorScheme
                                                            .outlineVariant,
                                                        width: 1,
                                                      ),
                                              ),
                                            ),
                                            child: isSelected
                                                ? Icon(
                                                    Icons.check,
                                                    size: 20,
                                                    color: swatchScheme
                                                        .onPrimaryContainer,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            palette.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: isSelected
                                                  ? colorScheme.primary
                                                  : colorScheme
                                                      .onSurfaceVariant,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: M3Spacing.lg),
                  Card.filled(
                    color: colorScheme.surfaceContainerHigh,
                    shape: M3Shapes.squircle(M3Spacing.xl),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.dns_outlined,
                                size: 22,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: M3Spacing.md),
                              Text(
                                'Backend PHP',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: M3Spacing.xl),
                          DropdownMenu<String>(
                            controller: _presetController,
                            expandedInsets: EdgeInsets.zero,
                            requestFocusOnTap: false,
                            label: const Text('Preset Server'),
                            initialSelection:
                                _presetValueForUrl(_urlController.text),
                            onSelected: (value) {
                              if (value == null ||
                                  value == _customPresetValue) {
                                return;
                              }
                              _urlController.text = value;
                              _presetController.text =
                                  _presetLabelForUrl(value);
                              setState(() {});
                            },
                            dropdownMenuEntries: [
                              ...AppSettings.presets.map(
                                (preset) => DropdownMenuEntry<String>(
                                  value: preset.url,
                                  label: preset.label,
                                  leadingIcon: const Icon(Icons.link),
                                ),
                              ),
                              const DropdownMenuEntry<String>(
                                value: _customPresetValue,
                                label: 'URL Kustom',
                                leadingIcon: Icon(Icons.edit_outlined),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          TextField(
                            controller: _urlController,
                            keyboardType: TextInputType.url,
                            onChanged: _onUrlEdited,
                            decoration: InputDecoration(
                              labelText: 'URL API',
                              hintText: 'http://localhost:8000/index.php',
                              border: const OutlineInputBorder(),
                              suffixIcon: _urlController.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Hapus URL',
                                      onPressed: () {
                                        _urlController.clear();
                                        _onUrlEdited('');
                                      },
                                      icon: const Icon(Icons.cancel_outlined),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 28),
                          TextField(
                            controller: _keyController,
                            obscureText: _obscureKey,
                            decoration: InputDecoration(
                              labelText: 'API Key',
                              hintText: AppSettings.defaultApiKey,
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                tooltip: _obscureKey
                                    ? 'Tampilkan API key'
                                    : 'Sembunyikan API key',
                                onPressed: () {
                                  setState(() => _obscureKey = !_obscureKey);
                                },
                                icon: Icon(
                                  _obscureKey
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          if (_testMessage != null) ...[
                            const SizedBox(height: M3Spacing.lg),
                            Card.filled(
                              color: _testSuccess == true
                                  ? colorScheme.secondaryContainer
                                  : colorScheme.errorContainer,
                              shape: M3Shapes.squircle(M3Spacing.lg),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: M3Spacing.lg,
                                  vertical: M3Spacing.md,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _testSuccess == true
                                          ? Icons.check_circle_outline
                                          : Icons.error_outline,
                                      size: 20,
                                      color: _testSuccess == true
                                          ? colorScheme.onSecondaryContainer
                                          : colorScheme.onErrorContainer,
                                    ),
                                    const SizedBox(width: M3Spacing.md),
                                    Expanded(
                                      child: Text(
                                        _testMessage!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: _testSuccess == true
                                              ? colorScheme
                                                  .onSecondaryContainer
                                              : colorScheme.onErrorContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: M3Spacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _isTesting ? null : _runConnectionTest,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  icon: _isTesting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering),
                  label: Text(
                    _isTesting ? 'Menguji...' : 'Tes Koneksi',
                  ),
                ),
              ),
              const SizedBox(width: M3Spacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saveAndClose,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
