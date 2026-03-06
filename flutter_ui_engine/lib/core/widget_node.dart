/// # WidgetNode
///
/// Represents a single node in a JSON-driven UI tree.
///
/// Every node has:
/// - [type]     — identifies which widget to render (e.g. `"heading"`, `"button"`)
/// - [props]    — arbitrary key/value configuration for that widget
/// - [children] — ordered sub-nodes that are rendered recursively
///
/// ## JSON Schema
///
/// ```json
/// {
///   "type": "column",
///   "props": { "spacing": 16 },
///   "children": [
///     { "type": "heading", "props": { "text": "Hello" } },
///     { "type": "button",  "props": { "label": "Tap me" } }
///   ]
/// }
/// ```
///
/// ## Creating from JSON
///
/// ```dart
/// final node = WidgetNode.fromJson(jsonDecode(jsonString));
/// ```
///
/// ## Creating in code
///
/// ```dart
/// final node = WidgetNode(
///   type: 'heading',
///   props: {'text': 'Welcome', 'fontSize': 32},
/// );
/// ```
class WidgetNode {
  /// The widget type identifier. Must match a key registered in [WidgetRegistry].
  final String type;

  /// Arbitrary configuration map passed verbatim to the widget builder.
  /// Keys and value types are defined by each individual widget builder.
  final Map<String, dynamic> props;

  /// Ordered list of child nodes. May be empty for leaf widgets.
  final List<WidgetNode> children;

  const WidgetNode({
    required this.type,
    this.props = const {},
    this.children = const [],
  });

  // ── Deserialization ─────────────────────────────────────────────────────────

  /// Constructs a [WidgetNode] from a decoded JSON map.
  ///
  /// The `children` field is parsed recursively so an entire UI tree can be
  /// hydrated from a single [Map].
  ///
  /// ```dart
  /// final node = WidgetNode.fromJson({
  ///   'type': 'row',
  ///   'props': {'spacing': 8},
  ///   'children': [
  ///     {'type': 'text', 'props': {'text': 'A'}},
  ///     {'type': 'text', 'props': {'text': 'B'}},
  ///   ],
  /// });
  /// ```
  factory WidgetNode.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'];
    final List<WidgetNode> children = rawChildren is List
        ? rawChildren
            .whereType<Map<String, dynamic>>()
            .map(WidgetNode.fromJson)
            .toList()
        : const [];

    final rawProps = json['props'];
    final Map<String, dynamic> props =
        rawProps is Map<String, dynamic> ? rawProps : const {};

    return WidgetNode(
      type: json['type'] as String? ?? 'unknown',
      props: props,
      children: children,
    );
  }

  // ── Serialization ───────────────────────────────────────────────────────────

  /// Serialises this node (and its descendants) back to a JSON-compatible [Map].
  Map<String, dynamic> toJson() => {
        'type': type,
        if (props.isNotEmpty) 'props': props,
        if (children.isNotEmpty)
          'children': children.map((c) => c.toJson()).toList(),
      };

  // ── Utilities ────────────────────────────────────────────────────────────────

  /// Returns a copy of this node with the given fields overridden.
  WidgetNode copyWith({
    String? type,
    Map<String, dynamic>? props,
    List<WidgetNode>? children,
  }) =>
      WidgetNode(
        type: type ?? this.type,
        props: props ?? this.props,
        children: children ?? this.children,
      );

  @override
  String toString() =>
      'WidgetNode(type: $type, props: $props, children: ${children.length})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WidgetNode &&
          type == other.type &&
          props.toString() == other.props.toString() &&
          children.length == other.children.length;

  @override
  int get hashCode => Object.hash(type, props.length, children.length);
}
