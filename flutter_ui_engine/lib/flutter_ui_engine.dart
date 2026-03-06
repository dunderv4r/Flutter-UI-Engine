/// # flutter_ui_engine
///
/// A modular Flutter UI engine that renders widget trees from JSON definitions.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:flutter_ui_engine/flutter_ui_engine.dart';
///
/// void main() {
///   // 1. Register all built-in widgets
///   final reg = WidgetRegistry.instance;
///   registerLayoutWidgets(reg);
///   registerContentWidgets(reg);
///   registerAdvancedWidgets(reg);
///
///   // 2. Describe UI as JSON
///   final json = {
///     'type': 'column',
///     'props': {'spacing': 16},
///     'children': [
///       {'type': 'heading', 'props': {'text': 'Hello World', 'level': 1}},
///       {'type': 'button',  'props': {'text': 'Tap me'}},
///     ],
///   };
///
///   // 3. Render
///   final renderer = UIRenderer(registry: reg);
///   final widget = renderer.renderJson(json);
///
///   runApp(MaterialApp(home: Scaffold(body: widget)));
/// }
/// ```
///
/// ## How JSON Nodes Are Rendered
///
/// ```
/// JSON Map  →  WidgetNode.fromJson()  →  UIRenderer.renderNode()
///                                              ↓
///                                     WidgetRegistry.get(type)
///                                              ↓
///                                     WidgetBuilderFunc(props, children)
///                                              ↓
///                                       Flutter Widget
/// ```
///
/// Every JSON node must have a `"type"` key that matches a registered builder.
/// Optional `"props"` is a flat Map of configuration values.
/// Optional `"children"` is a List of nested JSON nodes.
///
/// ## How to Register a New Widget
///
/// ```dart
/// // 1. Write a builder function
/// Widget myCardBuilder(Map<String, dynamic> props, List<Widget> children) {
///   return Card(
///     color: props['color'] != null ? Color(props['color'] as int) : null,
///     child: Padding(
///       padding: EdgeInsets.all((props['padding'] as num?)?.toDouble() ?? 16),
///       child: Column(children: children),
///     ),
///   );
/// }
///
/// // 2. Register it once at app start
/// WidgetRegistry.instance.register(
///   WidgetDefinition(
///     type: 'my_card',
///     builder: myCardBuilder,
///   )
/// );
///
/// // 3. Use it in JSON
/// final json = {
///   'type': 'my_card',
///   'props': {'padding': 20, 'color': 0xFFE8EAF6},
///   'children': [
///     {'type': 'text', 'props': {'text': 'Content here'}},
///   ],
/// };
/// ```
///
/// ## How to Extend the Engine
///
/// - **New widget category**: create a file in `lib/widgets/<category>/`,
///   write builder functions, and expose a `registerXxxWidgets(registry)` helper.
/// - **Custom error widget**: pass `errorWidgetBuilder` to [UIRenderer].
/// - **Unknown-type callback**: pass `onUnknownType` to [UIRenderer] for
///   logging or analytics.
/// - **Isolated registry**: use `WidgetRegistry` instead of
///   `WidgetRegistry.instance` for scoped/test trees.
library flutter_ui_engine;

// ── Core engine ──────────────────────────────────────────────────────────────

export 'core/widget_node.dart';
export 'core/widget_registry.dart';
export 'core/renderer.dart';

// ── Widget utilities ─────────────────────────────────────────────────────────

export 'widgets/utils/app_theme.dart';

// ── Layout widgets ───────────────────────────────────────────────────────────

export 'widgets/layout/layout_builders.dart';

// ── Content widgets ──────────────────────────────────────────────────────────

export 'widgets/content/content_widgets.dart';
export 'widgets/content/text_widget.dart';
export 'widgets/content/heading_widget.dart';
export 'widgets/content/button_widget.dart';
export 'widgets/content/image_widget.dart';
export 'widgets/content/icon_widget.dart';
export 'widgets/content/blockquote_widget.dart';

// ── Advanced widgets ─────────────────────────────────────────────────────────

export 'widgets/advanced/advanced_widgets.dart';
export 'widgets/advanced/carousel_widget.dart';
export 'widgets/advanced/gallery_widget.dart';
export 'widgets/advanced/tabs_widget.dart';
export 'widgets/advanced/accordion_widget.dart';
export 'widgets/advanced/video_widget.dart';
export 'widgets/advanced/map_widget.dart';

