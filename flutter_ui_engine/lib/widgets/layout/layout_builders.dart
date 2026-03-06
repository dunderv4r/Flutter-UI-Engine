import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Props helpers
// ─────────────────────────────────────────────────────────────────────────────
//
// These small utilities make builder functions readable by centralising
// the repetitive pattern of pulling typed values from a raw props map.

/// Returns a [double] from [props], or [fallback] if the key is absent or null.
double _double(Map<String, dynamic> props, String key,
        [double fallback = 0]) =>
    (props[key] as num?)?.toDouble() ?? fallback;

/// Returns a named submap from [props], or an empty map.
Map<String, dynamic> _sub(Map<String, dynamic> props, String key) =>
    props[key] is Map<String, dynamic>
        ? props[key] as Map<String, dynamic>
        : const {};

/// Converts an `int` colour value (0xAARRGGBB) from [props] to a [Color].
Color? _color(Map<String, dynamic> props, String key) =>
    props[key] is int ? Color(props[key] as int) : null;

/// Decodes a padding/margin entry which may be:
/// * a single `double`/`int`  → uniform insets
/// * a [Map] with `top`, `bottom`, `left`, `right` keys
EdgeInsets _insets(Map<String, dynamic> props, String key) {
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
  return EdgeInsets.zero;
}

/// Decodes a [BorderRadius] from:
/// * a single `double`/`int`  → uniform circular radius
/// * a [Map] with `topLeft`, `topRight`, `bottomLeft`, `bottomRight` keys
BorderRadius _radius(Map<String, dynamic> props, String key) {
  final v = props[key];
  if (v is num) return BorderRadius.circular(v.toDouble());
  if (v is Map<String, dynamic>) {
    return BorderRadius.only(
      topLeft: Radius.circular((v['topLeft'] as num?)?.toDouble() ?? 0),
      topRight: Radius.circular((v['topRight'] as num?)?.toDouble() ?? 0),
      bottomLeft: Radius.circular((v['bottomLeft'] as num?)?.toDouble() ?? 0),
      bottomRight:
          Radius.circular((v['bottomRight'] as num?)?.toDouble() ?? 0),
    );
  }
  return BorderRadius.zero;
}

/// Decodes an [Alignment] from a string key (e.g. `"center"`, `"topLeft"`).
Alignment _alignment(Map<String, dynamic> props, String key) {
  switch (props[key] as String?) {
    case 'topLeft':
      return Alignment.topLeft;
    case 'topCenter':
      return Alignment.topCenter;
    case 'topRight':
      return Alignment.topRight;
    case 'centerLeft':
      return Alignment.centerLeft;
    case 'center':
      return Alignment.center;
    case 'centerRight':
      return Alignment.centerRight;
    case 'bottomLeft':
      return Alignment.bottomLeft;
    case 'bottomCenter':
      return Alignment.bottomCenter;
    case 'bottomRight':
      return Alignment.bottomRight;
    default:
      return Alignment.topLeft;
  }
}

/// Decodes a [MainAxisAlignment] from a string.
MainAxisAlignment _mainAxis(Map<String, dynamic> props, String key) {
  switch (props[key] as String?) {
    case 'end':
      return MainAxisAlignment.end;
    case 'center':
      return MainAxisAlignment.center;
    case 'spaceBetween':
      return MainAxisAlignment.spaceBetween;
    case 'spaceAround':
      return MainAxisAlignment.spaceAround;
    case 'spaceEvenly':
      return MainAxisAlignment.spaceEvenly;
    default:
      return MainAxisAlignment.start;
  }
}

/// Decodes a [CrossAxisAlignment] from a string.
CrossAxisAlignment _crossAxis(Map<String, dynamic> props, String key) {
  switch (props[key] as String?) {
    case 'start':
      return CrossAxisAlignment.start;
    case 'end':
      return CrossAxisAlignment.end;
    case 'center':
      return CrossAxisAlignment.center;
    case 'stretch':
      return CrossAxisAlignment.stretch;
    case 'baseline':
      return CrossAxisAlignment.baseline;
    default:
      return CrossAxisAlignment.center;
  }
}

/// Inserts [SizedBox] gaps between [children] when [spacing] > 0.
List<Widget> _spaced(List<Widget> children, double spacing,
    {bool vertical = true}) {
  if (spacing <= 0 || children.length < 2) return children;
  final result = <Widget>[];
  for (int i = 0; i < children.length; i++) {
    result.add(children[i]);
    if (i < children.length - 1) {
      result.add(
          vertical ? SizedBox(height: spacing) : SizedBox(width: spacing));
    }
  }
  return result;
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. containerBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a general-purpose layout container.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `padding` | `double` \| `Map` | `0` | Inner spacing |
/// | `margin` | `double` \| `Map` | `0` | Outer spacing |
/// | `color` | `int` (0xAARRGGBB) | transparent | Background colour |
/// | `width` | `double` | unconstrained | Fixed width |
/// | `height` | `double` | unconstrained | Fixed height |
/// | `borderRadius` | `double` \| `Map` | `0` | Corner radius |
/// | `alignment` | `String` | `"topLeft"` | Child alignment |
/// | `gradient` | `Map` | — | Linear gradient (`colors`, `begin`, `end`) |
/// | `border` | `Map` | — | Border (`color`, `width`) |
/// | `shadow` | `Map` | — | Drop shadow (`color`, `blur`, `offsetX`, `offsetY`) |
/// | `clipBehavior` | `String` | `"none"` | Clip mode (`"antiAlias"`, `"hardEdge"`) |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "container",
///   "props": {
///     "padding": { "left": 16, "right": 16, "top": 24, "bottom": 24 },
///     "color": 4293848814,
///     "borderRadius": 12,
///     "shadow": { "blur": 8, "offsetY": 4, "color": 872415232 }
///   },
///   "children": [{ "type": "heading", "props": { "text": "Hello" } }]
/// }
/// ```
Widget containerBuilder(
  Map<String, dynamic> props,
  List<Widget> children,
) {
  // Decoration sub-props
  final bgColor = _color(props, 'color');
  final br = _radius(props, 'borderRadius');

  // Gradient
  Gradient? gradient;
  final gradMap = _sub(props, 'gradient');
  if (gradMap.isNotEmpty) {
    final rawColors = gradMap['colors'];
    if (rawColors is List) {
      gradient = LinearGradient(
        colors: rawColors.whereType<int>().map(Color.new).toList(),
        begin: _alignment({'a': gradMap['begin']}, 'a'),
        end: _alignment({'a': gradMap['end']}, 'a'),
      );
    }
  }

  // Border
  BoxBorder? border;
  final borderMap = _sub(props, 'border');
  if (borderMap.isNotEmpty) {
    border = Border.all(
      color: _color(borderMap, 'color') ?? Colors.black,
      width: _double(borderMap, 'width', 1),
    );
  }

  // Shadow
  List<BoxShadow>? shadows;
  final shadowMap = _sub(props, 'shadow');
  if (shadowMap.isNotEmpty) {
    shadows = [
      BoxShadow(
        color: _color(shadowMap, 'color') ?? Colors.black26,
        blurRadius: _double(shadowMap, 'blur', 4),
        offset: Offset(
          _double(shadowMap, 'offsetX'),
          _double(shadowMap, 'offsetY', 2),
        ),
        spreadRadius: _double(shadowMap, 'spread'),
      ),
    ];
  }

  final decoration = BoxDecoration(
    color: gradient == null ? bgColor : null,
    gradient: gradient,
    borderRadius: br,
    border: border,
    boxShadow: shadows,
  );

  // Clip behaviour
  Clip clip = Clip.none;
  switch (props['clipBehavior'] as String?) {
    case 'antiAlias':
      clip = Clip.antiAlias;
      break;
    case 'hardEdge':
      clip = Clip.hardEdge;
      break;
    case 'antiAliasWithSaveLayer':
      clip = Clip.antiAliasWithSaveLayer;
      break;
  }

  final child = children.length == 1
      ? children.first
      : children.isEmpty
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: children);

  return Container(
    width: props.containsKey('width') ? _double(props, 'width') : null,
    height: props.containsKey('height') ? _double(props, 'height') : null,
    padding: _insets(props, 'padding'),
    margin: _insets(props, 'margin'),
    alignment:
        props.containsKey('alignment') ? _alignment(props, 'alignment') : null,
    decoration: decoration,
    clipBehavior: clip,
    child: child,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. columnBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a vertical [Column] widget.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `spacing` | `double` | `0` | Gap between children |
/// | `mainAxisAlignment` | `String` | `"start"` | Vertical alignment |
/// | `crossAxisAlignment` | `String` | `"center"` | Horizontal alignment |
/// | `mainAxisSize` | `String` | `"min"` | `"min"` or `"max"` |
/// | `padding` | `double` \| `Map` | `0` | Outer padding |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "column",
///   "props": { "spacing": 16, "crossAxisAlignment": "start" },
///   "children": [
///     { "type": "heading", "props": { "text": "Title" } },
///     { "type": "text",    "props": { "text": "Body text" } }
///   ]
/// }
/// ```
Widget columnBuilder(
  Map<String, dynamic> props,
  List<Widget> children,
) {
  final spacing = _double(props, 'spacing');
  final mainAxisSize = props['mainAxisSize'] == 'max'
      ? MainAxisSize.max
      : MainAxisSize.min;
  final padding = _insets(props, 'padding');

  Widget col = Column(
    mainAxisSize: mainAxisSize,
    mainAxisAlignment: _mainAxis(props, 'mainAxisAlignment'),
    crossAxisAlignment: _crossAxis(props, 'crossAxisAlignment'),
    children: _spaced(children, spacing, vertical: true),
  );

  if (padding != EdgeInsets.zero) {
    col = Padding(padding: padding, child: col);
  }

  return col;
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. rowBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a horizontal [Row] widget.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `spacing` | `double` | `0` | Gap between children |
/// | `mainAxisAlignment` | `String` | `"start"` | Horizontal alignment |
/// | `crossAxisAlignment` | `String` | `"center"` | Vertical alignment |
/// | `mainAxisSize` | `String` | `"max"` | `"min"` or `"max"` |
/// | `padding` | `double` \| `Map` | `0` | Outer padding |
/// | `wrap` | `bool` | `false` | Use [Wrap] instead of [Row] for overflow |
/// | `runSpacing` | `double` | `0` | Spacing between wrap lines |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "row",
///   "props": {
///     "spacing": 12,
///     "mainAxisAlignment": "spaceBetween",
///     "crossAxisAlignment": "start"
///   },
///   "children": [
///     { "type": "icon",   "props": { "icon": "star" } },
///     { "type": "button", "props": { "label": "Rate" } }
///   ]
/// }
/// ```
Widget rowBuilder(
  Map<String, dynamic> props,
  List<Widget> children,
) {
  final spacing = _double(props, 'spacing');
  final padding = _insets(props, 'padding');
  final useWrap = props['wrap'] == true;

  Widget content;

  if (useWrap) {
    content = Wrap(
      spacing: spacing,
      runSpacing: _double(props, 'runSpacing'),
      alignment: WrapAlignment.start,
      children: children,
    );
  } else {
    final mainAxisSize = props['mainAxisSize'] == 'min'
        ? MainAxisSize.min
        : MainAxisSize.max;

    content = Row(
      mainAxisSize: mainAxisSize,
      mainAxisAlignment: _mainAxis(props, 'mainAxisAlignment'),
      crossAxisAlignment: _crossAxis(props, 'crossAxisAlignment'),
      children: _spaced(children, spacing, vertical: false),
    );
  }

  if (padding != EdgeInsets.zero) {
    return Padding(padding: padding, child: content);
  }
  return content;
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. spacerBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds an empty [SizedBox] used to inject whitespace into a layout.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `height` | `double` | `0` | Vertical space |
/// | `width` | `double` | `0` | Horizontal space |
/// | `flex` | `int` | — | If set, wraps in [Expanded] with the given flex |
///
/// ### Example JSON
///
/// ```json
/// { "type": "spacer", "props": { "height": 24 } }
/// ```
///
/// ```json
/// { "type": "spacer", "props": { "flex": 1 } }
/// ```
Widget spacerBuilder(
  Map<String, dynamic> props,
  List<Widget> children,
) {
  final flex = props['flex'];
  if (flex is int) {
    return Expanded(flex: flex, child: const SizedBox.shrink());
  }

  final h = props.containsKey('height') ? _double(props, 'height') : null;
  final w = props.containsKey('width') ? _double(props, 'width') : null;

  if (h == null && w == null) return const SizedBox(height: 16);
  return SizedBox(height: h, width: w);
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. dividerBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a horizontal or vertical visual separator.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `thickness` | `double` | `1` | Line thickness |
/// | `color` | `int` | Material default | Line colour |
/// | `indent` | `double` | `0` | Leading indent |
/// | `endIndent` | `double` | `0` | Trailing indent |
/// | `height` | `double` | `16` | Total vertical space consumed |
/// | `vertical` | `bool` | `false` | Render as [VerticalDivider] |
/// | `width` | `double` | `16` | Space for [VerticalDivider] |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "divider",
///   "props": { "thickness": 2, "color": 4288585374, "indent": 16 }
/// }
/// ```
Widget dividerBuilder(
  Map<String, dynamic> props,
  List<Widget> children,
) {
  final isVertical = props['vertical'] == true;
  final thickness = _double(props, 'thickness', 1);
  final color = _color(props, 'color');
  final indent = _double(props, 'indent');
  final endIndent = _double(props, 'endIndent');

  if (isVertical) {
    return VerticalDivider(
      thickness: thickness,
      color: color,
      indent: indent,
      endIndent: endIndent,
      width: _double(props, 'width', 16),
    );
  }

  return Divider(
    thickness: thickness,
    color: color,
    indent: indent,
    endIndent: endIndent,
    height: _double(props, 'height', 16),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Registration
// ─────────────────────────────────────────────────────────────────────────────

/// Registers all layout widget builders with the given [registry]
/// as [WidgetDefinition] objects — including default props and required prop
/// validation for each widget type.
///
/// Call this once during app initialisation — typically in `main()` —
/// before any rendering takes place:
///
/// ```dart
/// void main() {
///   registerLayoutWidgets(WidgetRegistry.instance);
///   runApp(const MyApp());
/// }
/// ```
///
/// Registered types: `container`, `column`, `row`, `spacer`, `divider`.
void registerLayoutWidgets(WidgetRegistry registry) {
  registry.registerAll([
    WidgetDefinition(
      type: 'container',
      builder: containerBuilder,
      defaultProps: const {
        'padding': 0,
        'margin': 0,
        'borderRadius': 0,
      },
      // No required props — all are optional; container renders empty by default.
    ),
    WidgetDefinition(
      type: 'column',
      builder: columnBuilder,
      defaultProps: const {
        'spacing': 0,
        'mainAxisAlignment': 'start',
        'crossAxisAlignment': 'center',
        'mainAxisSize': 'min',
      },
    ),
    WidgetDefinition(
      type: 'row',
      builder: rowBuilder,
      defaultProps: const {
        'spacing': 0,
        'mainAxisAlignment': 'start',
        'crossAxisAlignment': 'center',
        'mainAxisSize': 'max',
        'wrap': false,
        'runSpacing': 0,
      },
    ),
    WidgetDefinition(
      type: 'spacer',
      builder: spacerBuilder,
      defaultProps: const {
        'height': 16,
      },
    ),
    WidgetDefinition(
      type: 'divider',
      builder: dividerBuilder,
      defaultProps: const {
        'thickness': 1,
        'height': 16,
        'indent': 0,
        'endIndent': 0,
        'vertical': false,
      },
    ),
  ], overwrite: true);
}

