// ─────────────────────────────────────────────────────────────────────────────
// Widget Playground — Developer Tool (example_app)
// ─────────────────────────────────────────────────────────────────────────────
//
// PURPOSE:
//   A three-panel interactive tool for developers to test widgets from the
//   flutter_ui_engine library by editing JSON definitions and seeing live results.
//
// HOW TO USE:
//   1. Pick a widget from the LEFT PANEL preset list.
//   2. Edit the JSON in the RIGHT PANEL editor.
//   3. The CENTER PANEL re-renders on every keypress.
//
// HOW TO ADD A NEW PRESET:
//   → Open `_PlaygroundPresets` at the bottom of this file.
//   → Add a new `PlaygroundPreset` entry to `all`.
//   → Provide a JSON that matches what your widget builder expects.
//
// HOW TO DEBUG A WIDGET PROP:
//   → Deliberately set a prop to an unexpected type or value.
//   → The error box in the center panel will surface the exception message.
//   → Fix the JSON until the error goes away.
//
// HOW TO TEST A NEW WIDGET:
//   1. Register your builder with `WidgetRegistry.instance` before calling
//      `runApp()` (or in the `_PlaygroundScreenState.initState()` block).
//   2. Add its preset here.
//   3. Open the playground route.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Single import from the library — brings in engine + all widget builders.
import 'package:flutter_ui_engine/flutter_ui_engine.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public entry point
// ─────────────────────────────────────────────────────────────────────────────

/// Route: `/playground`
///
/// Navigator.pushNamed(context, '/playground');
class PlaygroundScreen extends StatelessWidget {
  const PlaygroundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaygroundScaffold();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scaffold + layout
// ─────────────────────────────────────────────────────────────────────────────

class _PlaygroundScaffold extends StatefulWidget {
  const _PlaygroundScaffold();

  @override
  State<_PlaygroundScaffold> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<_PlaygroundScaffold> {
  // ── state ──────────────────────────────────────────────────────────────────

  late final TextEditingController _jsonCtrl;
  late UIRenderer _renderer;
  String? _parseError;
  Widget? _preview;
  PlaygroundPreset? _activePreset;

  // ── lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    // Register all built-in widget builders.
    // NOTE FOR DEVELOPERS: add registerXxxWidgets(reg) here to expose new widgets.
    final reg = WidgetRegistry.instance;
    try { registerLayoutWidgets(reg); } catch (_) {}
    try { registerContentWidgets(reg); } catch (_) {}
    try { registerAdvancedWidgets(reg); } catch (_) {}

    _renderer = UIRenderer(
      registry: reg,
      onUnknownType: (type, props) {},
      errorWidgetBuilder: (type, props) => _EngineErrorCard(
        message: 'Unknown widget type: "$type"\n\n'
            'Make sure the widget is registered before using it here.',
      ),
    );

    final first = _PlaygroundPresets.all.first;
    _activePreset = first;
    _jsonCtrl = TextEditingController(
      text: _prettyPrintJson(first.json),
    );
    _renderFromController();
  }

  @override
  void dispose() {
    _jsonCtrl.dispose();
    super.dispose();
  }

  // ── rendering ──────────────────────────────────────────────────────────────

  void _renderFromController() {
    try {
      final decoded = jsonDecode(_jsonCtrl.text) as Map<String, dynamic>;
      final built = _renderer.renderJson(decoded);
      setState(() {
        _preview = built;
        _parseError = null;
      });
    } on FormatException catch (e) {
      setState(() => _parseError = 'JSON syntax error:\n${e.message}');
    } catch (e) {
      setState(() => _parseError = 'Render error:\n$e');
    }
  }

  void _loadPreset(PlaygroundPreset preset) {
    setState(() => _activePreset = preset);
    _jsonCtrl.text = _prettyPrintJson(preset.json);
    _renderFromController();
  }

  String _prettyPrintJson(Map<String, dynamic> json) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(json);
  }

  void _formatCurrentJson() {
    try {
      final decoded = jsonDecode(_jsonCtrl.text) as Map<String, dynamic>;
      _jsonCtrl.text = _prettyPrintJson(decoded);
    } catch (_) {}
  }

  void _copyJsonToClipboard() {
    Clipboard.setData(ClipboardData(text: _jsonCtrl.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('JSON copied to clipboard'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: _buildAppBar(cs),
      body: LayoutBuilder(
        builder: (ctx, constraints) {
          return constraints.maxWidth > 800
              ? _buildWideLayout()
              : _buildNarrowLayout();
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ColorScheme cs) {
    return AppBar(
      backgroundColor: const Color(0xFF1A1A24),
      foregroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.science_outlined, size: 14, color: cs.primary),
                const SizedBox(width: 6),
                Text(
                  'Widget Playground',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '— flutter_ui_engine developer tool',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.4),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        _AppBarButton(
          icon: Icons.format_align_left,
          label: 'Format',
          onTap: () {
            _formatCurrentJson();
            _renderFromController();
          },
        ),
        _AppBarButton(
          icon: Icons.copy,
          label: 'Copy JSON',
          onTap: _copyJsonToClipboard,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 220,
          child: _PresetPanel(
            presets: _PlaygroundPresets.all,
            active: _activePreset,
            onSelect: _loadPreset,
          ),
        ),
        const _PanelDivider(vertical: true),
        Expanded(
          flex: 3,
          child: _PreviewPanel(preview: _preview, error: _parseError),
        ),
        const _PanelDivider(vertical: true),
        Expanded(
          flex: 4,
          child: _JsonEditorPanel(
            controller: _jsonCtrl,
            onChanged: (_) => _renderFromController(),
            hasError: _parseError != null,
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      children: [
        _HorizontalPresetBar(
          presets: _PlaygroundPresets.all,
          active: _activePreset,
          onSelect: _loadPreset,
        ),
        const _PanelDivider(vertical: false),
        Expanded(child: _PreviewPanel(preview: _preview, error: _parseError)),
        const _PanelDivider(vertical: false),
        SizedBox(
          height: 280,
          child: _JsonEditorPanel(
            controller: _jsonCtrl,
            onChanged: (_) => _renderFromController(),
            hasError: _parseError != null,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LEFT PANEL: Preset list
// ─────────────────────────────────────────────────────────────────────────────

class _PresetPanel extends StatelessWidget {
  final List<PlaygroundPreset> presets;
  final PlaygroundPreset? active;
  final ValueChanged<PlaygroundPreset> onSelect;

  const _PresetPanel({
    required this.presets,
    required this.active,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, List<PlaygroundPreset>> groups = {};
    for (final p in presets) {
      groups.putIfAbsent(p.category, () => []).add(p);
    }

    return Container(
      color: const Color(0xFF13131B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Text(
              'WIDGET PRESETS',
              style: TextStyle(
                color: Color(0xFF7B7B8F),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final cat in groups.keys) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                    child: Text(
                      cat.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF5D5D70),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  for (final preset in groups[cat]!)
                    _PresetTile(
                      preset: preset,
                      isActive: active == preset,
                      onTap: () => onSelect(preset),
                    ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              '💡 Edit JSON → renders live',
              style: TextStyle(
                color: Color(0xFF5D5D70),
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  final PlaygroundPreset preset;
  final bool isActive;
  final VoidCallback onTap;

  const _PresetTile({
    required this.preset,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? cs.primary.withValues(alpha: 0.15) : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isActive ? cs.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(preset.icon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                preset.label,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFF9B9BAE),
                  fontSize: 12.5,
                  fontWeight:
                      isActive ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Horizontal preset bar (narrow layout)
// ─────────────────────────────────────────────────────────────────────────────

class _HorizontalPresetBar extends StatelessWidget {
  final List<PlaygroundPreset> presets;
  final PlaygroundPreset? active;
  final ValueChanged<PlaygroundPreset> onSelect;

  const _HorizontalPresetBar({
    required this.presets,
    required this.active,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 48,
      color: const Color(0xFF13131B),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemCount: presets.length,
        itemBuilder: (_, i) {
          final p = presets[i];
          final selected = active == p;
          return GestureDetector(
            onTap: () => onSelect(p),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? cs.primary : const Color(0xFF22222E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${p.icon} ${p.label}',
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF9B9BAE),
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CENTER PANEL: Live preview
// ─────────────────────────────────────────────────────────────────────────────

class _PreviewPanel extends StatelessWidget {
  final Widget? preview;
  final String? error;

  const _PreviewPanel({this.preview, this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            icon: Icons.preview_outlined,
            title: 'LIVE PREVIEW',
            trailing: Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: error != null ? Colors.red : Colors.green,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: error != null
                ? _ErrorDisplay(message: error!)
                : _WidgetPreview(child: preview),
          ),
        ],
      ),
    );
  }
}

class _WidgetPreview extends StatelessWidget {
  final Widget? child;
  const _WidgetPreview({this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const _CheckerboardBackground(),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckerboardBackground extends StatelessWidget {
  const _CheckerboardBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CheckerboardPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cellSize = 20.0;
    final paint1 = Paint()..color = const Color(0xFF111118);
    final paint2 = Paint()..color = const Color(0xFF16161F);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint1);
    for (double x = 0; x < size.width; x += cellSize) {
      for (double y = 0; y < size.height; y += cellSize) {
        if (((x / cellSize).floor() + (y / cellSize).floor()) % 2 == 0) {
          canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint2);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ErrorDisplay extends StatelessWidget {
  final String message;
  const _ErrorDisplay({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade400, size: 40),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade900.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: Colors.red.shade700.withValues(alpha: 0.6)),
            ),
            child: SelectableText(
              message,
              style: TextStyle(
                color: Colors.red.shade300,
                fontFamily: 'monospace',
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RIGHT PANEL: JSON editor
// ─────────────────────────────────────────────────────────────────────────────

class _JsonEditorPanel extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool hasError;

  const _JsonEditorPanel({
    required this.controller,
    required this.onChanged,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF11111A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            icon: Icons.data_object,
            title: 'JSON EDITOR',
            trailing: hasError
                ? const Text('INVALID',
                    style: TextStyle(
                        color: Colors.red,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2))
                : const Text('VALID ✓',
                    style: TextStyle(
                        color: Colors.green,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(
                  color: Color(0xFFCDD8FF),
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.65,
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                        color: hasError
                            ? Colors.red.shade700.withValues(alpha: 0.5)
                            : const Color(0xFF2D2D3E)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                        color: hasError
                            ? Colors.red.shade700.withValues(alpha: 0.5)
                            : const Color(0xFF2D2D3E)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                        color: hasError
                            ? Colors.red.shade700
                            : Theme.of(context).colorScheme.primary,
                        width: 1.5),
                  ),
                  fillColor: const Color(0xFF0D0D16),
                  filled: true,
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Text(
              '// Edits re-render instantly · Format: toolbar button',
              style: TextStyle(
                color: Color(0xFF3A3A55),
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared UI pieces
// ─────────────────────────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const _PanelHeader({
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A24),
        border: Border(bottom: BorderSide(color: Color(0xFF2D2D3E))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: const Color(0xFF5D5D70)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF7B7B8F),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

class _PanelDivider extends StatelessWidget {
  final bool vertical;
  const _PanelDivider({required this.vertical});

  @override
  Widget build(BuildContext context) {
    return vertical
        ? const VerticalDivider(
            width: 1, thickness: 1, color: Color(0xFF2D2D3E))
        : const Divider(
            height: 1, thickness: 1, color: Color(0xFF2D2D3E));
  }
}

class _AppBarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AppBarButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF9B9BAE),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }
}

class _EngineErrorCard extends StatelessWidget {
  final String message;
  const _EngineErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red.shade800,
                fontSize: 12,
                fontFamily: 'monospace',
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Preset model
// ─────────────────────────────────────────────────────────────────────────────

class PlaygroundPreset {
  final String label;
  final String icon;
  final String category;
  final Map<String, dynamic> json;

  const PlaygroundPreset({
    required this.label,
    required this.icon,
    required this.category,
    required this.json,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Built-in presets
// ─────────────────────────────────────────────────────────────────────────────
//
// HOW TO ADD YOUR OWN PRESET:
//
//   PlaygroundPreset(
//     label: 'My Widget',
//     icon: '🔧',
//     category: 'Custom',
//     json: {
//       'type': 'my_widget',       // must match what was registered
//       'props': { 'someParam': 'value' },
//     },
//   ),
// ─────────────────────────────────────────────────────────────────────────────

class _PlaygroundPresets {
  static const all = [
    // ── Layout ──────────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Container',
      icon: '📦',
      category: 'Layout',
      json: {
        'type': 'container',
        'props': {
          'padding': 20,
          'borderRadius': 16,
          'color': 0xFF6750A4,
          'shadow': {'blur': 12, 'offsetY': 4},
        },
        'children': [
          {
            'type': 'column',
            'props': {'spacing': 8, 'crossAxisAlignment': 'start'},
            'children': [
              {'type': 'heading', 'props': {'text': 'Container Widget', 'level': 2, 'color': 0xFFFFFFFF}},
              {'type': 'text', 'props': {'text': 'Configurable container with padding, radius, shadow, gradient.', 'color': 0xCCFFFFFF, 'fontSize': 14}},
            ],
          },
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Column',
      icon: '⬇️',
      category: 'Layout',
      json: {
        'type': 'column',
        'props': {'spacing': 12, 'crossAxisAlignment': 'stretch'},
        'children': [
          {'type': 'heading', 'props': {'text': 'Column Layout', 'level': 3}},
          {'type': 'text', 'props': {'text': 'Children stacked vertically with spacing and alignment.', 'fontSize': 14}},
          {'type': 'divider', 'props': {'thickness': 1}},
          {'type': 'text', 'props': {'text': '↑ Divider inserted between items', 'fontSize': 12, 'color': 0xFF9E9E9E}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Row',
      icon: '➡️',
      category: 'Layout',
      json: {
        'type': 'row',
        'props': {'spacing': 12, 'mainAxisAlignment': 'spaceAround'},
        'children': [
          {'type': 'container', 'props': {'width': 70.0, 'height': 70.0, 'borderRadius': 10, 'color': 0xFF6750A4}},
          {'type': 'container', 'props': {'width': 70.0, 'height': 70.0, 'borderRadius': 35, 'color': 0xFF9C27B0}},
          {'type': 'container', 'props': {'width': 70.0, 'height': 70.0, 'borderRadius': 10, 'color': 0xFF3F51B5}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Spacer',
      icon: '↔️',
      category: 'Layout',
      json: {
        'type': 'row',
        'children': [
          {'type': 'button', 'props': {'text': 'Left'}},
          {'type': 'spacer', 'props': {'flex': 1}},
          {'type': 'button', 'props': {'text': 'Right'}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Divider',
      icon: '➖',
      category: 'Layout',
      json: {
        'type': 'column',
        'children': [
          {'type': 'text', 'props': {'text': 'Above'}},
          {'type': 'divider', 'props': {'thickness': 2.0, 'color': 0xFFE0E0E0}},
          {'type': 'text', 'props': {'text': 'Below'}},
        ],
      },
    ),

    // ── Content ─────────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Text',
      icon: '📝',
      category: 'Content',
      json: {
        'type': 'column',
        'props': {'spacing': 8, 'crossAxisAlignment': 'start'},
        'children': [
          {'type': 'heading', 'props': {'text': 'Text Widget Props', 'level': 3}},
          {'type': 'text', 'props': {'text': 'Normal text at 14px (default)'}},
          {'type': 'text', 'props': {'text': 'Large bold text', 'fontSize': 20, 'fontWeight': 'bold'}},
          {'type': 'text', 'props': {'text': 'Italic in purple', 'italic': true, 'color': 0xFF6750A4}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Heading',
      icon: '🔤',
      category: 'Content',
      json: {
        'type': 'column',
        'props': {'spacing': 4, 'crossAxisAlignment': 'start'},
        'children': [
          {'type': 'heading', 'props': {'text': 'Heading Level 1', 'level': 1}},
          {'type': 'heading', 'props': {'text': 'Heading Level 2', 'level': 2, 'color': 0xFF6750A4}},
          {'type': 'heading', 'props': {'text': 'Heading Level 3', 'level': 3, 'color': 0xFF9C27B0}},
          {'type': 'heading', 'props': {'text': 'UPPERCASE H4', 'level': 4, 'uppercase': true, 'letterSpacing': 2.0}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Button',
      icon: '🔘',
      category: 'Content',
      json: {
        'type': 'column',
        'props': {'spacing': 12, 'crossAxisAlignment': 'stretch'},
        'children': [
          {'type': 'button', 'props': {'text': 'Primary Button', 'fullWidth': true}},
          {'type': 'button', 'props': {'text': 'Outlined Button', 'fullWidth': true, 'outlined': true}},
          {'type': 'button', 'props': {'text': 'Disabled', 'fullWidth': true, 'disabled': true}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Image',
      icon: '🖼️',
      category: 'Content',
      json: {
        'type': 'image',
        'props': {
          'src': 'https://picsum.photos/600/300?random=42',
          'height': 160.0,
          'fit': 'cover',
          'borderRadius': 12.0,
        },
      },
    ),
    PlaygroundPreset(
      label: 'Icon',
      icon: '⭐',
      category: 'Content',
      json: {
        'type': 'row',
        'props': {'spacing': 16, 'mainAxisAlignment': 'center'},
        'children': [
          {'type': 'icon', 'props': {'name': 'home', 'size': 32.0, 'color': 0xFF6750A4}},
          {'type': 'icon', 'props': {'name': 'star', 'size': 32.0, 'color': 0xFFFFC107}},
          {'type': 'icon', 'props': {'name': 'favorite', 'size': 32.0, 'color': 0xFFF44336}},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Blockquote',
      icon: '💬',
      category: 'Content',
      json: {
        'type': 'blockquote',
        'props': {
          'quote': 'The best way to predict the future is to invent it.',
          'author': 'Alan Kay',
          'accentColor': 0xFF6750A4,
          'fontSize': 17.0,
        },
      },
    ),

    // ── Advanced ─────────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Carousel',
      icon: '🎠',
      category: 'Advanced',
      json: {
        'type': 'carousel',
        'props': {'height': 200.0, 'autoPlay': true, 'autoPlayInterval': 3000, 'showIndicators': true, 'borderRadius': 12.0},
        'children': [
          {'type': 'container', 'props': {'color': 0xFF6750A4, 'alignment': 'center', 'padding': 20.0}, 'children': [
            {'type': 'heading', 'props': {'text': 'Slide 1 🚀', 'level': 2, 'color': 0xFFFFFFFF, 'align': 'center'}},
          ]},
          {'type': 'container', 'props': {'color': 0xFF9C27B0, 'alignment': 'center', 'padding': 20.0}, 'children': [
            {'type': 'heading', 'props': {'text': 'Slide 2 🌊', 'level': 2, 'color': 0xFFFFFFFF, 'align': 'center'}},
          ]},
          {'type': 'container', 'props': {'color': 0xFF3F51B5, 'alignment': 'center', 'padding': 20.0}, 'children': [
            {'type': 'heading', 'props': {'text': 'Slide 3 🌟', 'level': 2, 'color': 0xFFFFFFFF, 'align': 'center'}},
          ]},
        ],
      },
    ),
    PlaygroundPreset(
      label: 'Accordion',
      icon: '🪗',
      category: 'Advanced',
      json: {
        'type': 'accordion',
        'props': {
          'allowMultiple': false,
          'items': [
            {'title': 'What is flutter_ui_engine?', 'content': 'A runtime JSON-to-widget engine for Flutter.'},
            {'title': 'How do I add a custom widget?', 'content': 'Register a builder with WidgetRegistry.instance.register("my_type", builder).'},
            {'title': 'Does it support nesting?', 'content': 'Yes — to arbitrary depth.'},
          ],
        },
      },
    ),
    PlaygroundPreset(
      label: 'Gallery',
      icon: '🖼️',
      category: 'Advanced',
      json: {
        'type': 'gallery',
        'props': {
          'images': [
            'https://picsum.photos/200?random=1',
            'https://picsum.photos/200?random=2',
            'https://picsum.photos/200?random=3',
            'https://picsum.photos/200?random=4',
            'https://picsum.photos/200?random=5',
            'https://picsum.photos/200?random=6',
          ],
          'columns': 3,
          'spacing': 6.0,
          'borderRadius': 10.0,
        },
      },
    ),
    PlaygroundPreset(
      label: 'Tabs',
      icon: '📑',
      category: 'Advanced',
      json: {
        'type': 'tabs',
        'props': {
          'tabs': [
            {'label': 'Details', 'icon': 'info'},
            {'label': 'Reviews', 'icon': 'star'},
          ]
        },
        'children': [
          {'type': 'text', 'props': {'text': 'Product details go here...'}, 'children': []},
          {'type': 'text', 'props': {'text': 'Customer reviews go here...'}, 'children': []},
        ]
      },
    ),
    PlaygroundPreset(
      label: 'Video',
      icon: '▶️',
      category: 'Advanced',
      json: {
        'type': 'video',
        'props': {
          'url': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          'autoPlay': true,
          'looping': true,
          'aspectRatio': 1.7778
        }
      },
    ),
    PlaygroundPreset(
      label: 'Map',
      icon: '🗺️',
      category: 'Advanced',
      json: {
        'type': 'map',
        'props': {
          'lat': 37.422,
          'lng': -122.084,
          'zoom': 14.0,
          'height': 250.0,
          'markers': [
            {'id': 'm1', 'lat': 37.422, 'lng': -122.084, 'title': 'Googleplex'}
          ]
        }
      },
    ),

    // ── Feedback ─────────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Alert',
      icon: '🔔',
      category: 'Feedback',
      json: {
        'type': 'column',
        'props': {'spacing': 12},
        'children': [
          {'type': 'alert', 'props': {'type': 'success', 'title': 'Success!', 'message': 'Operation completed.'}},
          {'type': 'alert', 'props': {'type': 'error', 'title': 'Error', 'message': 'Connection failed.'}},
          {'type': 'alert', 'props': {'type': 'warning', 'message': 'Disk space is running low.'}},
          {'type': 'alert', 'props': {'type': 'info', 'message': 'Update available.'}},
        ],
      },
    ),

    // ── Composite ────────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Feature Card',
      icon: '🃏',
      category: 'Composite',
      json: {
        'type': 'container',
        'props': {'borderRadius': 16.0, 'padding': 20.0, 'shadow': {'blur': 16.0, 'offsetY': 4.0}, 'color': 0xFFFFFFFF},
        'children': [
          {
            'type': 'column',
            'props': {'spacing': 12, 'crossAxisAlignment': 'start'},
            'children': [
              {'type': 'row', 'props': {'spacing': 12}, 'children': [
                {'type': 'icon', 'props': {'name': 'bolt', 'size': 28.0, 'color': 0xFFFF9800, 'circle': true, 'circleColor': 0xFFFFF3E0}},
                {'type': 'heading', 'props': {'text': 'Blazing Fast', 'level': 3}},
              ]},
              {'type': 'text', 'props': {'text': 'Renders at 60fps on all platforms.', 'fontSize': 14}},
              {'type': 'button', 'props': {'text': 'Learn More →', 'outlined': true}},
            ],
          },
        ],
      },
    ),

    // ── Edge Cases ───────────────────────────────────────────────────────────
    PlaygroundPreset(
      label: 'Error State',
      icon: '❌',
      category: 'Edge Cases',
      json: {
        'type': 'column',
        'props': {'spacing': 12},
        'children': [
          {'type': 'heading', 'props': {'text': 'Error Handling Demo', 'level': 3}},
          {'type': 'unknown_widget_type_xyz', 'props': {}},
          {'type': 'text', 'props': {'text': '↑ Unknown type — engine shows error card, does not crash.', 'fontSize': 12, 'color': 0xFF9E9E9E}},
        ],
      },
    ),
  ];
}
