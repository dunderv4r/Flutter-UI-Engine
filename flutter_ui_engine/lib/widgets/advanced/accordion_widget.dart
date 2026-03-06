import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// accordionBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a list of expandable [ExpansionTile] panels.
///
/// Items are passed via props (not children) so they can carry both title and
/// body in a self-contained JSON definition.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `items` | `List<Map>` | `[]` | List of `{title, content, icon?}` objects |
/// | `allowMultiple` | `bool` | `true` | Allow more than one panel open at once |
/// | `initiallyExpanded` | `bool` | `false` | Expand all panels on first render |
/// | `iconColor` | `int` | — | Expand icon colour |
/// | `titleColor` | `int` | — | Title text colour |
/// | `contentColor` | `int` | — | Content text colour |
/// | `backgroundColor` | `int` | — | Panel background colour |
/// | `collapsedBackgroundColor` | `int` | — | Collapsed panel background |
/// | `divider` | `bool` | `true` | Show divider between panels |
/// | `titleFontSize` | `double` | `15` | Title font size |
/// | `contentFontSize` | `double` | `14` | Content font size |
/// | `borderRadius` | `double` | `0` | Card corner radius |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "accordion",
///   "props": {
///     "items": [
///       { "title": "Question 1", "content": "Answer 1" },
///       { "title": "Question 2", "content": "Answer 2", "icon": "help" }
///     ]
///   }
/// }
/// ```
Widget accordionBuilder(Map<String, dynamic> props, List<Widget> children) {
  final rawItems = props['items'] as List?;
  if (rawItems == null || rawItems.isEmpty) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text('No accordion items', style: TextStyle(color: Colors.grey)),
    );
  }

  final items = rawItems.whereType<Map>().toList();
  final allowMultiple = props['allowMultiple'] != false;
  final initiallyExpanded = props['initiallyExpanded'] == true;
  final showDivider = props['divider'] != false;
  final radius = (props['borderRadius'] as num?)?.toDouble() ?? 0;

  final iconColor =
      props['iconColor'] is int ? Color(props['iconColor'] as int) : null;
  final titleColor =
      props['titleColor'] is int ? Color(props['titleColor'] as int) : null;
  final contentColor =
      props['contentColor'] is int ? Color(props['contentColor'] as int) : null;
  final bgColor = props['backgroundColor'] is int
      ? Color(props['backgroundColor'] as int)
      : null;
  final collapsedBg = props['collapsedBackgroundColor'] is int
      ? Color(props['collapsedBackgroundColor'] as int)
      : null;

  final titleSize =
      (props['titleFontSize'] as num?)?.toDouble() ?? 15;
  final contentSize =
      (props['contentFontSize'] as num?)?.toDouble() ?? 14;

  return _AccordionWidget(
    items: items.cast<Map>(),
    allowMultiple: allowMultiple,
    initiallyExpanded: initiallyExpanded,
    showDivider: showDivider,
    borderRadius: radius,
    iconColor: iconColor,
    titleColor: titleColor,
    contentColor: contentColor,
    backgroundColor: bgColor,
    collapsedBackgroundColor: collapsedBg,
    titleFontSize: titleSize,
    contentFontSize: contentSize,
  );
}

// ── StatefulWidget internals ──────────────────────────────────────────────────

class _AccordionWidget extends StatefulWidget {
  final List<Map> items;
  final bool allowMultiple;
  final bool initiallyExpanded;
  final bool showDivider;
  final double borderRadius;
  final Color? iconColor;
  final Color? titleColor;
  final Color? contentColor;
  final Color? backgroundColor;
  final Color? collapsedBackgroundColor;
  final double titleFontSize;
  final double contentFontSize;

  const _AccordionWidget({
    required this.items,
    required this.allowMultiple,
    required this.initiallyExpanded,
    required this.showDivider,
    required this.borderRadius,
    this.iconColor,
    this.titleColor,
    this.contentColor,
    this.backgroundColor,
    this.collapsedBackgroundColor,
    required this.titleFontSize,
    required this.contentFontSize,
  });

  @override
  State<_AccordionWidget> createState() => _AccordionWidgetState();
}

class _AccordionWidgetState extends State<_AccordionWidget> {
  late List<bool> _expanded;

  @override
  void initState() {
    super.initState();
    _expanded =
        List.generate(widget.items.length, (_) => widget.initiallyExpanded);
  }

  void _toggle(int index) {
    setState(() {
      if (!widget.allowMultiple) {
        for (int i = 0; i < _expanded.length; i++) {
          _expanded[i] = i == index ? !_expanded[i] : false;
        }
      } else {
        _expanded[index] = !_expanded[index];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[];

    for (int i = 0; i < widget.items.length; i++) {
      final item = widget.items[i];
      final title = item['title'] as String? ?? 'Item ${i + 1}';
      final content = item['content'] as String? ?? '';
      final isExpanded = _expanded[i];

      tiles.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isExpanded
                ? (widget.backgroundColor ??
                    Theme.of(context).colorScheme.surface)
                : (widget.collapsedBackgroundColor ??
                    Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)),
            borderRadius: widget.borderRadius > 0 && tiles.isEmpty
                ? BorderRadius.vertical(
                    top: Radius.circular(widget.borderRadius))
                : widget.borderRadius > 0 &&
                        i == widget.items.length - 1
                    ? BorderRadius.vertical(
                        bottom: Radius.circular(widget.borderRadius))
                    : BorderRadius.zero,
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => _toggle(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: widget.titleFontSize,
                            fontWeight: FontWeight.w600,
                            color: widget.titleColor,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.expand_more,
                            color: widget.iconColor, size: 22),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    content,
                    style: TextStyle(
                      fontSize: widget.contentFontSize,
                      color: widget.contentColor,
                      height: 1.6,
                    ),
                  ),
                ),
                crossFadeState: isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
              if (widget.showDivider && i < widget.items.length - 1)
                const Divider(height: 1),
            ],
          ),
        ),
      );
    }

    Widget result = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: tiles,
    );

    if (widget.borderRadius > 0) {
      result = ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: result,
      );
    }

    return result;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [accordionBuilder] under the type `"accordion"`.
void registerAccordionWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'accordion',
      builder: accordionBuilder,
      defaultProps: const {
        'items': [],
        'allowMultiple': true,
        'initiallyExpanded': false,
        'divider': true,
        'titleFontSize': 15,
        'contentFontSize': 14,
        'borderRadius': 0,
      },
    ),
    overwrite: true,
  );
}
