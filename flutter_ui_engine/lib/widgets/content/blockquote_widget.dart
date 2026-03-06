import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// blockquoteBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a styled quote card widget.
///
/// ### Layout
///
/// ```
/// ┌──────────────────────────────────────────────┐
/// │  ❝  (accent mark)                            │
/// │                                              │
/// │  "Quote text rendered in italic."            │
/// │                                              │
/// │  ─── Author Name                             │
/// └──────────────────────────────────────────────┘
/// ```
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `quote` | `String` | `""` | The quoted text |
/// | `author` | `String` | — | Attribution below the quote |
/// | `backgroundColor` | `int` (0xAARRGGBB) | `#F5F3FF` (lavender) | Card background |
/// | `textColor` | `int` | `#1F2937` (dark grey) | Quote text colour |
/// | `accentColor` | `int` | `#7C3AED` (purple) | Left bar + quotation mark colour |
/// | `borderRadius` | `double` | `12` | Card corner radius |
/// | `fontSize` | `double` | `16` | Quote font size |
/// | `authorFontSize` | `double` | `13` | Author font size |
/// | `showAccentBar` | `bool` | `true` | Left coloured border bar |
/// | `showQuoteMark` | `bool` | `true` | Large opening `"` decoration |
/// | `padding` | `double` | `20` | Inner card padding |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "blockquote",
///   "props": {
///     "quote": "Faith is taking the first step even when you don't see the whole staircase.",
///     "author": "Martin Luther King Jr.",
///     "accentColor": 4285479117
///   }
/// }
/// ```
Widget blockquoteBuilder(Map<String, dynamic> props, List<Widget> children) {
  final quote = props['quote'] as String? ?? '';
  final author = props['author'] as String?;

  final bgColor = props['backgroundColor'] is int
      ? Color(props['backgroundColor'] as int)
      : const Color(0xFFF5F3FF);

  final textColor = props['textColor'] is int
      ? Color(props['textColor'] as int)
      : const Color(0xFF1F2937);

  final accentColor = props['accentColor'] is int
      ? Color(props['accentColor'] as int)
      : const Color(0xFF7C3AED);

  final borderRadius =
      (props['borderRadius'] as num?)?.toDouble() ?? 12;
  final quoteFontSize = (props['fontSize'] as num?)?.toDouble() ?? 16;
  final authorFontSize = (props['authorFontSize'] as num?)?.toDouble() ?? 13;
  final showBar = props['showAccentBar'] != false;
  final showMark = props['showQuoteMark'] != false;
  final padding = (props['padding'] as num?)?.toDouble() ?? 20;

  return Container(
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Left accent bar ─────────────────────────────────────────────
            if (showBar)
              Container(width: 4, color: accentColor),

            // ── Content ─────────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Opening quotation mark
                    if (showMark)
                      Text(
                        '\u201C',
                        style: TextStyle(
                          fontSize: 48,
                          height: 0.8,
                          color: accentColor.withValues(alpha: 0.4),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (showMark) const SizedBox(height: 4),

                    // Quote body
                    Text(
                      quote,
                      style: TextStyle(
                        fontSize: quoteFontSize,
                        fontStyle: FontStyle.italic,
                        color: textColor,
                        height: 1.65,
                      ),
                    ),

                    // Author
                    if (author != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 1.5,
                            color: accentColor.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              author,
                              style: TextStyle(
                                fontSize: authorFontSize,
                                fontWeight: FontWeight.w600,
                                color: textColor.withValues(alpha: 0.65),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [blockquoteBuilder] under the type `"blockquote"`.
void registerBlockquoteWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'blockquote',
      builder: blockquoteBuilder,
      defaultProps: const {
        'quote': '',
        'borderRadius': 12,
        'fontSize': 16,
        'authorFontSize': 13,
        'showAccentBar': true,
        'showQuoteMark': true,
        'padding': 20,
      },
    ),
    overwrite: true,
  );
}
