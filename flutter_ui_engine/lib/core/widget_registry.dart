import 'package:flutter/material.dart';

/// Signature for a function that builds a Flutter [Widget] from a node's
/// merged [props] map and its already-rendered [children] list.
typedef WidgetBuilderFunc = Widget Function(
  Map<String, dynamic> props,
  List<Widget> children,
);

// ─────────────────────────────────────────────────────────────────────────────
// WidgetDefinition
// ─────────────────────────────────────────────────────────────────────────────

/// # WidgetDefinition
///
/// Describes a single registered widget type with its metadata, defaults, and
/// validation rules.
///
/// The [UIRenderer] uses this information to:
///
/// 1. **Merge** the node's JSON props with [defaultProps] so widgets always
///    receive sensible values even when props are omitted.
/// 2. **Validate** that all [requiredProps] are present in the merged props
///    before calling [builder] — missing props surface as a clear error widget.
/// 3. **Build** the widget by calling [builder] with the merged, validated props.
///
/// ## Defining a widget
///
/// ```dart
/// final myCardDefinition = WidgetDefinition(
///   type: 'my_card',
///   defaultProps: {
///     'padding': 16,
///     'borderRadius': 8,
///     'elevation': 2,
///   },
///   requiredProps: [],              // no required props — all have defaults
///   builder: (props, children) {
///     return Card(
///       elevation: (props['elevation'] as num).toDouble(),
///       child: Padding(
///         padding: EdgeInsets.all((props['padding'] as num).toDouble()),
///         child: Column(children: children),
///       ),
///     );
///   },
/// );
///
/// WidgetRegistry.instance.register(myCardDefinition);
/// ```
///
/// ## Requiring a prop
///
/// ```dart
/// final videoDefinition = WidgetDefinition(
///   type: 'video',
///   defaultProps: {
///     'autoPlay':     false,
///     'looping':      false,
///     'showControls': true,
///     'aspectRatio':  1.7778,
///     'muted':        false,
///     'borderRadius': 0,
///   },
///   requiredProps: ['url'],   // ← engine will show error if 'url' is missing
///   builder: videoBuilder,
/// );
/// ```
class WidgetDefinition {
  /// The JSON `"type"` string that maps to this widget (e.g. `"button"`).
  final String type;

  /// Props applied as fallbacks when the JSON node omits them.
  ///
  /// The JSON node's own props always take precedence:
  /// `mergedProps = {...defaultProps, ...nodeProps}`
  final Map<String, dynamic> defaultProps;

  /// Prop keys that MUST be present (after merging with [defaultProps]).
  ///
  /// If any are absent the renderer returns a descriptive error widget instead
  /// of calling [builder], preventing null crashes inside widget code.
  final List<String> requiredProps;

  /// The function that turns merged props + rendered children into a [Widget].
  final WidgetBuilderFunc builder;

  const WidgetDefinition({
    required this.type,
    required this.builder,
    this.defaultProps = const {},
    this.requiredProps = const [],
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// WidgetRegistry
// ─────────────────────────────────────────────────────────────────────────────

/// # WidgetRegistry
///
/// A central lookup table that maps widget-type strings to [WidgetDefinition]
/// objects.  The [UIRenderer] queries this registry for every JSON node.
///
/// ## Registering a widget
///
/// ```dart
/// // Primary API — register via WidgetDefinition
/// WidgetRegistry.instance.register(WidgetDefinition(
///   type: 'my_card',
///   defaultProps: {'padding': 16},
///   requiredProps: ['title'],
///   builder: (props, children) {
///     return Card(child: Text(props['title'] as String));
///   },
/// ));
/// ```
///
/// For quick one-off builders without metadata (no defaults / no validation):
///
/// ```dart
/// WidgetRegistry.instance.registerBuilder(
///   'my_text',
///   (props, children) => Text(props['text'] as String? ?? ''),
/// );
/// ```
///
/// ## Singleton vs isolated registries
///
/// Use [WidgetRegistry.instance] to share one registry across the app, or
/// `WidgetRegistry()` to create fresh isolated registries (useful in tests).
class WidgetRegistry {
  // ── Singleton ───────────────────────────────────────────────────────────────

  /// Application-wide shared instance.
  static final WidgetRegistry instance = WidgetRegistry._internal();

  WidgetRegistry._internal();

  /// Creates a fresh, independent registry.
  factory WidgetRegistry() => WidgetRegistry._internal();

  // ── Internal state ───────────────────────────────────────────────────────────

  final Map<String, WidgetDefinition> _definitions = {};

  // ── Registration API ─────────────────────────────────────────────────────────

  /// Registers a [WidgetDefinition].
  ///
  /// If a definition is already registered for [definition.type] and
  /// [overwrite] is `false` (default), an [AssertionError] fires in debug mode.
  ///
  /// ```dart
  /// registry.register(WidgetDefinition(
  ///   type: 'heading',
  ///   defaultProps: {'level': 2, 'color': 0xFF000000},
  ///   requiredProps: ['text'],
  ///   builder: headingBuilder,
  /// ));
  /// ```
  void register(WidgetDefinition definition, {bool overwrite = false}) {
    assert(
      overwrite || !_definitions.containsKey(definition.type),
      'WidgetRegistry: a definition for "${definition.type}" is already '
      'registered. Pass overwrite: true to replace it.',
    );
    _definitions[definition.type] = definition;
  }

  /// Registers multiple [WidgetDefinition]s at once.
  ///
  /// ```dart
  /// registry.registerAll([textDefinition, headingDefinition, buttonDefinition]);
  /// ```
  void registerAll(List<WidgetDefinition> definitions,
      {bool overwrite = false}) {
    for (final d in definitions) {
      register(d, overwrite: overwrite);
    }
  }

  /// Convenience helper: register a raw builder function with no defaults or
  /// required-prop validation.
  ///
  /// Equivalent to:
  /// ```dart
  /// registry.register(WidgetDefinition(type: type, builder: builder));
  /// ```
  void registerBuilder(
    String type,
    WidgetBuilderFunc builder, {
    bool overwrite = false,
    Map<String, dynamic> defaultProps = const {},
    List<String> requiredProps = const [],
  }) {
    register(
      WidgetDefinition(
        type: type,
        builder: builder,
        defaultProps: defaultProps,
        requiredProps: requiredProps,
      ),
      overwrite: overwrite,
    );
  }

  /// Removes the definition for [type]. Returns `true` if it existed.
  bool unregister(String type) => _definitions.remove(type) != null;

  /// Removes all registered definitions.
  void clear() => _definitions.clear();

  // ── Lookup API ───────────────────────────────────────────────────────────────

  /// Returns the [WidgetDefinition] for [type], or `null` if none is registered.
  WidgetDefinition? getDefinition(String type) => _definitions[type];

  /// Returns the builder function for [type], or `null`.
  ///
  /// Prefer [getDefinition] to access defaults and validation rules.
  WidgetBuilderFunc? get(String type) => _definitions[type]?.builder;

  /// Returns `true` if a definition is registered for [type].
  bool has(String type) => _definitions.containsKey(type);

  /// Read-only view of all currently registered type names.
  Set<String> get registeredTypes => Set.unmodifiable(_definitions.keys);

  /// Total number of registered definitions.
  int get length => _definitions.length;
}
