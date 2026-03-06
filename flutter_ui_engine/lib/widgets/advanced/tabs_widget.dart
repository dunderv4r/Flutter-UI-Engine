import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// tabsBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a [DefaultTabController] + [TabBar] + [TabBarView] widget.
///
/// Children are the content panels for each tab (one child per tab label).
/// If the number of labels doesn't match children, the smaller count is used.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `tabs` | `List<String>` | `[]` | Tab label strings |
/// | `tabBarColor` | `int` | theme surface | Tab bar background |
/// | `indicatorColor` | `int` | theme primary | Active indicator colour |
/// | `labelColor` | `int` | theme primary | Selected label colour |
/// | `unselectedLabelColor` | `int` | — | Unselected label colour |
/// | `isScrollable` | `bool` | `false` | Horizontally scrollable tabs |
/// | `tabHeight` | `double` | `46` | Tab bar height |
/// | `contentHeight` | `double?` | — | Fixed content panel height |
/// | `borderRadius` | `double` | `0` | Clip radius for entire widget |
/// | `indicatorWeight` | `double` | `2` | Indicator thickness |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "tabs",
///   "props": { "tabs": ["Description", "Reviews", "FAQ"] },
///   "children": [
///     { "type": "text", "props": { "text": "Product info..." } },
///     { "type": "text", "props": { "text": "Customer reviews..." } },
///     { "type": "text", "props": { "text": "FAQ content..." } }
///   ]
/// }
/// ```
Widget tabsBuilder(Map<String, dynamic> props, List<Widget> children) {
  return _TabsWidget(props: props, panels: children);
}

// ── StatefulWidget internals ──────────────────────────────────────────────────

class _TabsWidget extends StatefulWidget {
  final Map<String, dynamic> props;
  final List<Widget> panels;

  const _TabsWidget({required this.props, required this.panels});

  @override
  State<_TabsWidget> createState() => _TabsWidgetState();
}

class _TabsWidgetState extends State<_TabsWidget>
    with SingleTickerProviderStateMixin {
  late TabController _controller;
  late List<String> _labels;

  @override
  void initState() {
    super.initState();
    _labels = (widget.props['tabs'] as List?)
            ?.whereType<String>()
            .toList() ??
        [];
    final count = _effectiveCount;
    _controller = TabController(length: count, vsync: this);
  }

  int get _effectiveCount {
    final tabCount = _labels.length;
    final childCount = widget.panels.length;
    if (tabCount == 0 && childCount == 0) return 0;
    // Use min so we never exceed available data on either side
    if (tabCount > 0 && childCount > 0) return tabCount < childCount ? tabCount : childCount;
    return tabCount > 0 ? tabCount : childCount;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = _effectiveCount;

    if (count == 0) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No tabs defined', style: TextStyle(color: Colors.grey)),
      );
    }

    final tabBarColor = widget.props['tabBarColor'] is int
        ? Color(widget.props['tabBarColor'] as int)
        : theme.colorScheme.surface;
    final indicatorColor = widget.props['indicatorColor'] is int
        ? Color(widget.props['indicatorColor'] as int)
        : theme.colorScheme.primary;
    final labelColor = widget.props['labelColor'] is int
        ? Color(widget.props['labelColor'] as int)
        : theme.colorScheme.primary;
    final unselectedColor = widget.props['unselectedLabelColor'] is int
        ? Color(widget.props['unselectedLabelColor'] as int)
        : theme.colorScheme.onSurface.withValues(alpha: 0.55);

    final isScrollable = widget.props['isScrollable'] == true;
    final tabHeight = (widget.props['tabHeight'] as num?)?.toDouble() ?? 46;
    final contentHeight = (widget.props['contentHeight'] as num?)?.toDouble();
    final radius = (widget.props['borderRadius'] as num?)?.toDouble() ?? 0;
    final indicatorWeight =
        (widget.props['indicatorWeight'] as num?)?.toDouble() ?? 2;

    // Build labels, filling in generic "Tab N" when labels are fewer than panels
    final labels = List.generate(count, (i) {
      return i < _labels.length ? _labels[i] : 'Tab ${i + 1}';
    });

    Widget widget_ = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Tab bar ──────────────────────────────────────────────────────
        Material(
          color: tabBarColor,
          child: TabBar(
            controller: _controller,
            isScrollable: isScrollable,
            indicatorColor: indicatorColor,
            labelColor: labelColor,
            unselectedLabelColor: unselectedColor,
            indicatorWeight: indicatorWeight,
            tabs: labels
                .map((l) => Tab(height: tabHeight, text: l))
                .toList(),
          ),
        ),

        // ── Content panels ───────────────────────────────────────────────
        SizedBox(
          height: contentHeight ?? 260,
          child: TabBarView(
            controller: _controller,
            children: List.generate(
              count,
              (i) => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: i < widget.panels.length
                    ? widget.panels[i]
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );

    if (radius > 0) {
      widget_ = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: widget_,
      );
    }

    return widget_;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [tabsBuilder] under the type `"tabs"`.
void registerTabsWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'tabs',
      builder: tabsBuilder,
      defaultProps: const {
        'tabs': [],
        'isScrollable': false,
        'tabHeight': 46,
        'borderRadius': 0,
        'indicatorWeight': 2,
      },
    ),
    overwrite: true,
  );
}
