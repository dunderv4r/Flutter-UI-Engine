import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// textBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a plain [Text] widget from props.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `text` | `String` | `""` | Content to display |
/// | `fontSize` | `double` | `14` | Font size in logical pixels |
/// | `fontWeight` | `String` | `"normal"` | `"normal"` · `"bold"` · `"w100"`–`"w900"` |
/// | `color` | `int` (0xAARRGGBB) | theme `onSurface` | Text colour |
/// | `align` | `String` | `"start"` | `"start"` · `"center"` · `"end"` · `"justify"` |
/// | `lineHeight` | `double` | — | Line-height multiplier |
/// | `letterSpacing` | `double` | — | Spacing between characters |
/// | `italic` | `bool` | `false` | Italic style |
/// | `maxLines` | `int` | — | Clamp to N lines |
/// | `overflow` | `String` | `"clip"` | `"ellipsis"` · `"fade"` · `"clip"` |
/// | `selectable` | `bool` | `false` | Allow text selection |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "text",
///   "props": {
///     "text": "Hello world",
///     "fontSize": 16,
///     "fontWeight": "w500",
///     "color": 4278190080,
///     "align": "center"
///   }
/// }
/// ```
Widget textBuilder(Map<String, dynamic> props, List<Widget> children) {
  final content = props['text'] as String? ?? '';
  final style = TextStyle(
    fontSize: (props['fontSize'] as num?)?.toDouble() ?? 14,
    fontWeight: _fontWeight(props['fontWeight'] as String?),
    color: props['color'] is int ? Color(props['color'] as int) : null,
    height: (props['lineHeight'] as num?)?.toDouble(),
    letterSpacing: (props['letterSpacing'] as num?)?.toDouble(),
    fontStyle:
        props['italic'] == true ? FontStyle.italic : FontStyle.normal,
  );

  final align = _textAlign(props['align'] as String?);
  final maxLines = props['maxLines'] as int?;
  final overflow = _overflow(props['overflow'] as String?);
  final selectable = props['selectable'] == true;

  if (selectable) {
    return SelectableText(content,
        style: style, textAlign: align, maxLines: maxLines);
  }

  return Text(content,
      style: style, textAlign: align, maxLines: maxLines, overflow: overflow);
}

// ── Helpers ───────────────────────────────────────────────────────────────────

FontWeight _fontWeight(String? v) {
  switch (v) {
    case 'bold':
      return FontWeight.bold;
    case 'w100':
      return FontWeight.w100;
    case 'w200':
      return FontWeight.w200;
    case 'w300':
      return FontWeight.w300;
    case 'w400':
      return FontWeight.w400;
    case 'w500':
      return FontWeight.w500;
    case 'w600':
      return FontWeight.w600;
    case 'w700':
      return FontWeight.w700;
    case 'w800':
      return FontWeight.w800;
    case 'w900':
      return FontWeight.w900;
    default:
      return FontWeight.normal;
  }
}

TextAlign _textAlign(String? v) {
  switch (v) {
    case 'center':
      return TextAlign.center;
    case 'end':
    case 'right':
      return TextAlign.end;
    case 'justify':
      return TextAlign.justify;
    default:
      return TextAlign.start;
  }
}

TextOverflow _overflow(String? v) {
  switch (v) {
    case 'ellipsis':
      return TextOverflow.ellipsis;
    case 'fade':
      return TextOverflow.fade;
    default:
      return TextOverflow.clip;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [textBuilder] under the type `"text"` with default props and
/// required-prop validation.
///
/// ```dart
/// registerTextWidget(WidgetRegistry.instance);
/// ```
void registerTextWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'text',
      builder: textBuilder,
      defaultProps: const {
        'text': '',
        'fontSize': 14,
        'fontWeight': 'normal',
        'italic': false,
        'align': 'start',
        'selectable': false,
        'overflow': 'clip',
      },
      // 'text' has a default of '' so is not strictly required — callers may
      // omit it intentionally for an empty spacer text.
    ),
    overwrite: true,
  );
}

