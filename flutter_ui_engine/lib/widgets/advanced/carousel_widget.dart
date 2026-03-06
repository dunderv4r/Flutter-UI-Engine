import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// carouselBuilder  (entry point for the engine)
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a horizontally scrollable [PageView] carousel.
///
/// Children are the pre-rendered slide widgets passed by [UIRenderer].
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `height` | `double` | `220` | Fixed height of the carousel |
/// | `autoPlay` | `bool` | `false` | Auto-advance slides |
/// | `autoPlayInterval` | `int` | `3000` | Milliseconds between advances |
/// | `viewportFraction` | `double` | `1.0` | Fraction of width per slide |
/// | `showIndicators` | `bool` | `true` | Dot indicators below slides |
/// | `indicatorColor` | `int` | — | Active dot colour |
/// | `borderRadius` | `double` | `0` | Clip radius for slides |
/// | `loop` | `bool` | `false` | Loop infinitely |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "carousel",
///   "props": { "height": 240, "autoPlay": true, "autoPlayInterval": 4000 },
///   "children": [
///     { "type": "image", "props": { "src": "https://..." } },
///     { "type": "image", "props": { "src": "https://..." } }
///   ]
/// }
/// ```
Widget carouselBuilder(Map<String, dynamic> props, List<Widget> children) {
  return _CarouselWidget(props: props, slides: children);
}

// ── StatefulWidget internals ──────────────────────────────────────────────────

class _CarouselWidget extends StatefulWidget {
  final Map<String, dynamic> props;
  final List<Widget> slides;

  const _CarouselWidget({required this.props, required this.slides});

  @override
  State<_CarouselWidget> createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<_CarouselWidget> {
  late final PageController _controller;
  Timer? _timer;
  int _current = 0;

  double get _height => (widget.props['height'] as num?)?.toDouble() ?? 220;
  bool get _autoPlay => widget.props['autoPlay'] == true;
  bool get _loop => widget.props['loop'] == true;
  int get _interval => (widget.props['autoPlayInterval'] as int?) ?? 3000;
  bool get _showDots => widget.props['showIndicators'] != false;
  double get _viewportFraction =>
      (widget.props['viewportFraction'] as num?)?.toDouble() ?? 1.0;
  double get _borderRadius =>
      (widget.props['borderRadius'] as num?)?.toDouble() ?? 0;

  @override
  void initState() {
    super.initState();
    _controller =
        PageController(viewportFraction: _viewportFraction, initialPage: 0);
    if (_autoPlay && widget.slides.length > 1) _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(milliseconds: _interval), (_) {
      if (!mounted) return;
      final count = widget.slides.length;
      final next = (_current + 1) % count;
      if (!_loop && _current == count - 1) return;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) {
      return SizedBox(
        height: _height,
        child: const Center(
            child: Text('No slides', style: TextStyle(color: Colors.grey))),
      );
    }

    final Color activeColor = widget.props['indicatorColor'] is int
        ? Color(widget.props['indicatorColor'] as int)
        : Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: _showDots ? _height + 28 : _height,
      child: Column(
        children: [
          // ── PageView ────────────────────────────────────────────────────
          SizedBox(
            height: _height,
            child: PageView.builder(
              controller: _controller,
              itemCount: _loop ? null : widget.slides.length,
              onPageChanged: (i) =>
                  setState(() => _current = i % widget.slides.length),
              itemBuilder: (_, i) {
                final slide = widget.slides[i % widget.slides.length];
                if (_borderRadius > 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(_borderRadius),
                        child: slide),
                  );
                }
                return slide;
              },
            ),
          ),

          // ── Dot indicators ──────────────────────────────────────────────
          if (_showDots) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.slides.length, (i) {
                final active = i == _current % widget.slides.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 7,
                  width: active ? 20 : 7,
                  decoration: BoxDecoration(
                    color: active
                        ? activeColor
                        : activeColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [carouselBuilder] under the type `"carousel"`.
void registerCarouselWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'carousel',
      builder: carouselBuilder,
      defaultProps: const {
        'height': 220,
        'autoPlay': false,
        'loop': false,
        'autoPlayInterval': 3000,
        'viewportFraction': 1.0,
        'showIndicators': true,
        'borderRadius': 0,
      },
    ),
    overwrite: true,
  );
}
