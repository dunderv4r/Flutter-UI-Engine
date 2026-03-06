import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// galleryBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a [GridView] image gallery from a list of URLs.
///
/// Tapping any image opens a fullscreen viewer with swipe-to-dismiss.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `images` | `List<String>` | `[]` | Image URL list |
/// | `columns` | `int` | `3` | Grid column count |
/// | `spacing` | `double` | `4` | Gap between cells |
/// | `borderRadius` | `double` | `4` | Cell corner radius |
/// | `aspectRatio` | `double` | `1.0` | Width/height ratio per cell |
/// | `shrinkWrap` | `bool` | `true` | Shrink to content height |
/// | `fit` | `String` | `"cover"` | BoxFit for each image |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "gallery",
///   "props": {
///     "images": ["https://...", "https://..."],
///     "columns": 3,
///     "spacing": 4,
///     "borderRadius": 8
///   }
/// }
/// ```
Widget galleryBuilder(Map<String, dynamic> props, List<Widget> children) {
  final images = (props['images'] as List?)
          ?.whereType<String>()
          .toList() ??
      [];
  final columns = (props['columns'] as int?) ?? 3;
  final spacing = (props['spacing'] as num?)?.toDouble() ?? 4;
  final radius = (props['borderRadius'] as num?)?.toDouble() ?? 4;
  final ratio = (props['aspectRatio'] as num?)?.toDouble() ?? 1.0;
  final shrink = props['shrinkWrap'] != false;
  final fit = _boxFit(props['fit'] as String?);

  if (images.isEmpty) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: Text('No images', style: TextStyle(color: Colors.grey))),
    );
  }

  return GridView.builder(
    shrinkWrap: shrink,
    physics: shrink ? const NeverScrollableScrollPhysics() : null,
    padding: EdgeInsets.zero,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: ratio,
    ),
    itemCount: images.length,
    itemBuilder: (context, index) {
      final url = images[index];
      return GestureDetector(
        onTap: () => _openViewer(context, images, index),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: CachedNetworkImage(
            imageUrl: url,
            fit: fit,
            placeholder: (_, __) => Container(
              color: Colors.grey.shade200,
              child: const Center(
                  child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )),
            ),
            errorWidget: (_, __, ___) => Container(
              color: Colors.red.shade50,
              child:
                  Icon(Icons.broken_image, color: Colors.red.shade300, size: 24),
            ),
          ),
        ),
      );
    },
  );
}

// ── Fullscreen viewer ─────────────────────────────────────────────────────────

void _openViewer(BuildContext context, List<String> images, int initial) {
  Navigator.of(context).push(PageRouteBuilder(
    opaque: false,
    barrierColor: Colors.black87,
    pageBuilder: (_, __, ___) =>
        _FullscreenGallery(images: images, initial: initial),
  ));
}

class _FullscreenGallery extends StatefulWidget {
  final List<String> images;
  final int initial;
  const _FullscreenGallery({required this.images, required this.initial});

  @override
  State<_FullscreenGallery> createState() => _FullscreenGalleryState();
}

class _FullscreenGalleryState extends State<_FullscreenGallery> {
  late final PageController _ctrl;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    _ctrl = PageController(initialPage: widget.initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => Center(
              child: InteractiveViewer(
                child: CachedNetworkImage(imageUrl: widget.images[i]),
              ),
            ),
          ),
          // Close button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          // Counter
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  '${_current + 1} / ${widget.images.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

BoxFit _boxFit(String? v) {
  switch (v) {
    case 'contain':   return BoxFit.contain;
    case 'fill':      return BoxFit.fill;
    case 'fitWidth':  return BoxFit.fitWidth;
    case 'fitHeight': return BoxFit.fitHeight;
    case 'none':      return BoxFit.none;
    default:          return BoxFit.cover;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [galleryBuilder] under the type `"gallery"`.
void registerGalleryWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'gallery',
      builder: galleryBuilder,
      defaultProps: const {
        'images': [],
        'columns': 3,
        'spacing': 4,
        'borderRadius': 4,
        'aspectRatio': 1.0,
        'shrinkWrap': true,
        'fit': 'cover',
      },
    ),
    overwrite: true,
  );
}
