import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// buttonBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds an [ElevatedButton] widget.
///
/// Children are intentionally **ignored** — the label is provided via props.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `text` | `String` | `"Button"` | Button label |
/// | `backgroundColor` | `int` (0xAARRGGBB) | theme `primary` | Fill colour |
/// | `textColor` | `int` | theme `onPrimary` | Label colour |
/// | `fontSize` | `double` | `15` | Label font size |
/// | `fontWeight` | `String` | `"w600"` | Label font weight |
/// | `padding` | `double` \| `Map` | `{h:20, v:12}` | Internal padding |
/// | `borderRadius` | `double` | `8` | Corner radius |
/// | `fullWidth` | `bool` | `false` | Expand to fill available width |
/// | `outlined` | `bool` | `false` | Render as [OutlinedButton] instead |
/// | `disabled` | `bool` | `false` | Disable tap |
/// | `elevation` | `double` | — | Shadow elevation |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "button",
///   "props": {
///     "text": "Continue",
///     "backgroundColor": 4284612846,
///     "textColor": 4294967295,
///     "borderRadius": 24,
///     "fullWidth": true
///   }
/// }
/// ```
Widget buttonBuilder(Map<String, dynamic> props, List<Widget> children) {
  final label = props['text'] as String? ?? 'Button';
  final disabled = props['disabled'] == true;
  final fullWidth = props['fullWidth'] == true;
  final outlined = props['outlined'] == true;
  final borderRadius =
      (props['borderRadius'] as num?)?.toDouble() ?? 8;
  final fontSize = (props['fontSize'] as num?)?.toDouble() ?? 15;
  final elevation = (props['elevation'] as num?)?.toDouble();

  final bgColor = props['backgroundColor'] is int
      ? Color(props['backgroundColor'] as int)
      : null;
  final fgColor = props['textColor'] is int
      ? Color(props['textColor'] as int)
      : null;

  final insets = _insets(props, 'padding',
      fallback: const EdgeInsets.symmetric(horizontal: 20, vertical: 12));

  final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius));

  final labelWidget = Text(
    label,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: _fontWeight(props['fontWeight'] as String? ?? 'w600'),
    ),
  );

  Widget btn;
  if (outlined) {
    btn = OutlinedButton(
      onPressed: disabled ? null : () {},
      style: OutlinedButton.styleFrom(
        foregroundColor: fgColor ?? bgColor,
        padding: insets,
        shape: shape,
        side: BorderSide(color: bgColor ?? Colors.transparent, width: 1.5),
      ),
      child: labelWidget,
    );
  } else {
    btn = ElevatedButton(
      onPressed: disabled ? null : () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        padding: insets,
        shape: shape,
        elevation: elevation,
      ),
      child: labelWidget,
    );
  }

  if (fullWidth) return SizedBox(width: double.infinity, child: btn);
  return btn;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

EdgeInsets _insets(Map<String, dynamic> props, String key,
    {EdgeInsets fallback = EdgeInsets.zero}) {
  final v = props[key];
  if (v is num) return EdgeInsets.all(v.toDouble());
  if (v is Map<String, dynamic>) {
    return EdgeInsets.only(
      top: (v['top'] as num?)?.toDouble() ?? 0,
      bottom: (v['bottom'] as num?)?.toDouble() ?? 0,
      left: (v['left'] as num?)?.toDouble() ?? 0,
      right: (v['right'] as num?)?.toDouble() ?? 0,
    );
  }
  return fallback;
}

FontWeight _fontWeight(String? v) {
  switch (v) {
    case 'bold':
      return FontWeight.bold;
    case 'w100': return FontWeight.w100;
    case 'w200': return FontWeight.w200;
    case 'w300': return FontWeight.w300;
    case 'w400': return FontWeight.w400;
    case 'w500': return FontWeight.w500;
    case 'w600': return FontWeight.w600;
    case 'w700': return FontWeight.w700;
    case 'w800': return FontWeight.w800;
    case 'w900': return FontWeight.w900;
    default:     return FontWeight.normal;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [buttonBuilder] under the type `"button"`.
void registerButtonWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'button',
      builder: buttonBuilder,
      defaultProps: const {
        'text': 'Button',
        'fontSize': 15,
        'fontWeight': 'w600',
        'borderRadius': 8,
        'fullWidth': false,
        'outlined': false,
        'disabled': false,
        'padding': {'top': 12, 'bottom': 12, 'left': 20, 'right': 20},
      },
    ),
    overwrite: true,
  );
}
