import 'package:flutter/material.dart';
import 'widget_node.dart';
import 'widget_registry.dart';

/// # UIRenderer
///
/// Converts a [WidgetNode] tree into a live Flutter widget tree by:
///
/// 1. **Resolving** the [WidgetDefinition] for each node's type.
/// 2. **Merging** the node's JSON props with the definition's [defaultProps].
/// 3. **Validating** that all [requiredProps] are present in the merged props.
/// 4. **Building** the widget by calling the definition's builder function.
/// 5. **Falling back** to a descriptive error widget when validation fails or
///    an unknown type is encountered — the app never crashes.
///
/// ## Basic usage
///
/// ```dart
/// final node = WidgetNode.fromJson({
///   'type': 'column',
///   'props': {'spacing': 12, 'crossAxisAlignment': 'start'},
///   'children': [
///     {'type': 'heading', 'props': {'text': 'Hello World'}},
///     {'type': 'button',  'props': {'text': 'Tap me'}},
///   ],
/// });
///
/// final renderer = UIRenderer(registry: WidgetRegistry.instance);
/// final widget = renderer.renderNode(node);
/// ```
///
/// ## Prop merging
///
/// When a [WidgetDefinition] declares `defaultProps`, those values fill in for
/// any props that the JSON node omits:
///
/// ```
/// definition.defaultProps  =  { 'fontSize': 14, 'color': 0xFF000000 }
/// node.props               =  { 'fontSize': 20 }
/// merged props             =  { 'fontSize': 20, 'color': 0xFF000000 }
///                                      ↑ node wins   ↑ default fills in
/// ```
///
/// ## Validation
///
/// If a required prop is missing from the merged props the renderer displays:
///
/// ```
/// ┌─────────────────────────────────────────────────┐
/// │ ⚠  Widget "video" — missing required prop "url" │
/// │    Add "url" to this node's props map.          │
/// └─────────────────────────────────────────────────┘
/// ```
class UIRenderer {
  /// The registry used to look up [WidgetDefinition] instances.
  final WidgetRegistry registry;

  /// Called whenever an unknown type is encountered.
  final void Function(String type, Map<String, dynamic> props)? onUnknownType;

  /// Overrides the default error placeholder for unknown widget types.
  final Widget Function(String type, Map<String, dynamic> props)?
      errorWidgetBuilder;

  const UIRenderer({
    required this.registry,
    this.onUnknownType,
    this.errorWidgetBuilder,
  });

  // ── Public API ────────────────────────────────────────────────────────────────

  /// Renders [node] and all of its descendants into a Flutter [Widget] tree.
  ///
  /// ### Algorithm
  ///
  /// 1. **Recurse** — render each child node first (depth-first, left-to-right).
  /// 2. **Resolve** — find the [WidgetDefinition] for `node.type`.
  /// 3. **Merge** — combine `definition.defaultProps` with `node.props`
  ///    (node props win on conflict).
  /// 4. **Validate** — check all `definition.requiredProps` exist in merged map.
  /// 5. **Build** — call `definition.builder(mergedProps, renderedChildren)`.
  /// 6. **Fallback** — return error widget on unknown type or failed validation.
  Widget renderNode(WidgetNode node) {
    // Step 1 — render children depth-first so parents receive live widgets.
    final List<Widget> renderedChildren =
        node.children.map(renderNode).toList();

    // Step 2 — resolve the definition.
    final definition = registry.getDefinition(node.type);

    if (definition == null) {
      onUnknownType?.call(node.type, node.props);
      return _buildUnknownTypeWidget(node.type, node.props);
    }

    // Step 3 — merge defaultProps → nodeProps (node wins on conflict).
    final Map<String, dynamic> mergedProps = {
      ...definition.defaultProps,
      ...node.props,
    };

    // Step 4 — validate required props.
    final missing = definition.requiredProps
        .where((key) => !mergedProps.containsKey(key) || mergedProps[key] == null)
        .toList();

    if (missing.isNotEmpty) {
      return _buildMissingPropsWidget(node.type, missing, mergedProps);
    }

    // Step 5 — delegate construction to the registered builder.
    return definition.builder(mergedProps, renderedChildren);
  }

  /// Convenience: render a list of [WidgetNode]s into a list of [Widget]s.
  List<Widget> renderAll(List<WidgetNode> nodes) =>
      nodes.map(renderNode).toList();

  /// Renders a node tree parsed directly from a JSON-compatible [Map].
  ///
  /// Shorthand for `renderer.renderNode(WidgetNode.fromJson(json))`.
  Widget renderJson(Map<String, dynamic> json) =>
      renderNode(WidgetNode.fromJson(json));

  // ── Error widgets ──────────────────────────────────────────────────────────

  Widget _buildUnknownTypeWidget(
      String type, Map<String, dynamic> props) {
    if (errorWidgetBuilder != null) {
      return errorWidgetBuilder!(type, props);
    }
    return _EngineErrorWidget(
      icon: Icons.help_outline,
      title: 'Unknown widget type: "$type"',
      detail: 'Make sure this type is registered with '
          'WidgetRegistry.instance.register(...) before rendering.',
    );
  }

  Widget _buildMissingPropsWidget(
    String type,
    List<String> missing,
    Map<String, dynamic> mergedProps,
  ) {
    final missingList = missing.map((k) => '"$k"').join(', ');
    return _EngineErrorWidget(
      icon: Icons.warning_amber_outlined,
      title: 'Widget "$type" — missing required '
          '${missing.length == 1 ? "prop" : "props"}: $missingList',
      detail: 'Add the missing ${missing.length == 1 ? "key" : "keys"} to '
              'this node\'s "props" map.\n'
              'Current props keys: '
              '${mergedProps.keys.isEmpty ? "(none)" : mergedProps.keys.join(", ")}',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared error placeholder
// ─────────────────────────────────────────────────────────────────────────────

/// Displayed instead of crashing when the renderer encounters an invalid node.
class _EngineErrorWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _EngineErrorWidget({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        border: Border.all(color: const Color(0xFFFF9800)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFE65100), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFBF360C),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                  ),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: Color(0xFFE65100),
                      fontSize: 11,
                      fontFamily: 'monospace',
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
