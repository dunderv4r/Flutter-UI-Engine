import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// imageBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds an image widget from a URL.
///
/// Uses `CachedNetworkImage` for network URLs (with placeholder + error state)
/// and `Image.asset` when [src] starts with `"assets/"`.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `src` | `String` | — | Image URL or asset path |
/// | `width` | `double` | unconstrained | Fixed width |
/// | `height` | `double` | unconstrained | Fixed height |
/// | `fit` | `String` | `"cover"` | `"cover"` · `"contain"` · `"fill"` · `"fitWidth"` · `"fitHeight"` · `"none"` · `"scaleDown"` |
/// | `borderRadius` | `double` | `0` | Corner radius |
/// | `alt` | `String` | — | Shown while loading or on error |
/// | `color` | `int` | — | Colour filter blended over the image |
/// | `colorBlend` | `String` | `"srcIn"` | [BlendMode] name for `color` filter |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "image",
///   "props": {
///     "src": "https://picsum.photos/400/200",
///     "width": 400,
///     "height": 200,
///     "fit": "cover",
///     "borderRadius": 12
///   }
/// }
/// ```
Widget imageBuilder(Map<String, dynamic> props, List<Widget> children) {
  final src = props['src'] as String? ?? '';
  final width = (props['width'] as num?)?.toDouble();
  final height = (props['height'] as num?)?.toDouble();
  final fit = _boxFit(props['fit'] as String?);
  final radius = (props['borderRadius'] as num?)?.toDouble() ?? 0;
  final alt = props['alt'] as String?;

  Color? colorFilter;
  BlendMode? blendMode;
  if (props['color'] is int) {
    colorFilter = Color(props['color'] as int);
    blendMode = _blendMode(props['colorBlend'] as String?);
  }

  Widget img;

  if (src.startsWith('assets/')) {
    // Local asset
    img = Image.asset(
      src,
      width: width,
      height: height,
      fit: fit,
      color: colorFilter,
      colorBlendMode: blendMode,
      errorBuilder: (_, __, ___) => _error(width, height, alt),
    );
  } else if (src.isEmpty) {
    img = _placeholder(width, height, alt);
  } else {
    // Network image with caching
    img = CachedNetworkImage(
      imageUrl: src,
      width: width,
      height: height,
      fit: fit,
      color: colorFilter,
      colorBlendMode: blendMode,
      placeholder: (_, __) => _placeholder(width, height, alt),
      errorWidget: (_, __, ___) => _error(width, height, alt),
    );
  }

  if (radius > 0) {
    img = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: img,
    );
  }

  return img;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

BoxFit _boxFit(String? v) {
  switch (v) {
    case 'contain':    return BoxFit.contain;
    case 'fill':       return BoxFit.fill;
    case 'fitWidth':   return BoxFit.fitWidth;
    case 'fitHeight':  return BoxFit.fitHeight;
    case 'none':       return BoxFit.none;
    case 'scaleDown':  return BoxFit.scaleDown;
    default:           return BoxFit.cover;
  }
}

BlendMode _blendMode(String? v) {
  switch (v) {
    case 'multiply':   return BlendMode.multiply;
    case 'screen':     return BlendMode.screen;
    case 'overlay':    return BlendMode.overlay;
    case 'colorBurn':  return BlendMode.colorBurn;
    case 'color':      return BlendMode.color;
    default:           return BlendMode.srcIn;
  }
}

Widget _placeholder(double? w, double? h, String? label) => Container(
      width: w,
      height: h ?? 120,
      color: Colors.grey.shade200,
      child: Center(
        child: label != null
            ? Text(label, style: TextStyle(color: Colors.grey.shade500))
            : Icon(Icons.image, color: Colors.grey.shade400, size: 40),
      ),
    );

Widget _error(double? w, double? h, String? label) => Container(
      width: w,
      height: h ?? 120,
      color: Colors.red.shade50,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image, color: Colors.red.shade300, size: 32),
            if (label != null)
              Text(label,
                  style: TextStyle(fontSize: 12, color: Colors.red.shade300)),
          ],
        ),
      ),
    );

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [imageBuilder] under the type `"image"`.
void registerImageWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'image',
      builder: imageBuilder,
      defaultProps: const {
        'fit': 'cover',
        'borderRadius': 0,
        'colorBlend': 'srcIn',
      },
      requiredProps: ['src'],
    ),
    overwrite: true,
  );
}
