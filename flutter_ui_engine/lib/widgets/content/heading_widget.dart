import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// headingBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a styled heading (h1–h6) [Text] widget.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `text` | `String` | `""` | Heading content |
/// | `level` | `int` | `2` | 1 (largest) → 6 (smallest). Controls font size and weight |
/// | `color` | `int` (0xAARRGGBB) | theme `onSurface` | Text colour |
/// | `align` | `String` | `"start"` | `"start"` · `"center"` · `"end"` |
/// | `uppercase` | `bool` | `false` | Transform text to uppercase |
/// | `letterSpacing` | `double` | — | Character spacing |
///
/// ### Level → font size mapping
///
/// | Level | Font size | Weight |
/// |---|---|---|
/// | 1 | 32 | w800 |
/// | 2 | 28 | w700 |
/// | 3 | 24 | w700 |
/// | 4 | 20 | w600 |
/// | 5 | 18 | w600 |
/// | 6 | 16 | w600 |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "heading",
///   "props": {
///     "text": "Welcome Back",
///     "level": 1,
///     "color": 4283215696,
///     "align": "center"
///   }
/// }
/// ```
Widget headingBuilder(Map<String, dynamic> props, List<Widget> children) {
  final text = props['text'] as String? ?? '';
  final level = (props['level'] as int?)?.clamp(1, 6) ?? 2;
  final color = props['color'] is int ? Color(props['color'] as int) : null;
  final letterSpacing = (props['letterSpacing'] as num?)?.toDouble();
  final uppercase = props['uppercase'] == true;

  final (fontSize, fontWeight) = _levelStyle(level);

  final align = _textAlign(props['align'] as String?);

  return Text(
    uppercase ? text.toUpperCase() : text,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    ),
    textAlign: align,
  );
}

// ── Level → (fontSize, fontWeight) ───────────────────────────────────────────

(double, FontWeight) _levelStyle(int level) {
  switch (level) {
    case 1:
      return (32, FontWeight.w800);
    case 2:
      return (28, FontWeight.w700);
    case 3:
      return (24, FontWeight.w700);
    case 4:
      return (20, FontWeight.w600);
    case 5:
      return (18, FontWeight.w600);
    default: // 6
      return (16, FontWeight.w600);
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

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [headingBuilder] under the type `"heading"`.
void registerHeadingWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'heading',
      builder: headingBuilder,
      defaultProps: const {
        'text': '',
        'level': 2,
        'align': 'start',
        'uppercase': false,
      },
      // 'text' defaults to empty string so it's not strictly required
    ),
    overwrite: true,
  );
}
