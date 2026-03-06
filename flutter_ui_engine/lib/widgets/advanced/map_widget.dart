import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// mapBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds a Google Map widget using `google_maps_flutter`.
///
/// > **Setup required:** Add your Google Maps API key to
/// > `android/app/src/main/AndroidManifest.xml` (Android) and
/// > `ios/Runner/AppDelegate.swift` (iOS) before the map will render.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `lat` | `double` | `0.0` | Latitude of initial camera position |
/// | `lng` | `double` | `0.0` | Longitude of initial camera position |
/// | `zoom` | `double` | `12` | Initial zoom level (1–20) |
/// | `height` | `double` | `300` | Widget height |
/// | `markers` | `List<Map>` | `[]` | List of `{lat, lng, title?, snippet?}` |
/// | `myLocationEnabled` | `bool` | `false` | Show blue dot for current location |
/// | `mapType` | `String` | `"normal"` | `"normal"` · `"satellite"` · `"hybrid"` · `"terrain"` |
/// | `zoomControls` | `bool` | `true` | Show zoom +/- buttons |
/// | `scrollEnabled` | `bool` | `true` | Allow map scrolling |
/// | `borderRadius` | `double` | `0` | Clip radius for the map area |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "map",
///   "props": {
///     "lat": 40.7128,
///     "lng": -74.0060,
///     "zoom": 12,
///     "height": 280,
///     "markers": [
///       { "lat": 40.7128, "lng": -74.0060, "title": "New York City" }
///     ]
///   }
/// }
/// ```
Widget mapBuilder(Map<String, dynamic> props, List<Widget> children) {
  return _MapWidget(props: props);
}

// ── StatefulWidget internals ──────────────────────────────────────────────────

class _MapWidget extends StatefulWidget {
  final Map<String, dynamic> props;
  const _MapWidget({required this.props});

  @override
  State<_MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<_MapWidget> {
  GoogleMapController? _controller;

  double get _lat => (widget.props['lat'] as num?)?.toDouble() ?? 0.0;
  double get _lng => (widget.props['lng'] as num?)?.toDouble() ?? 0.0;
  double get _zoom => (widget.props['zoom'] as num?)?.toDouble() ?? 12;
  double get _height => (widget.props['height'] as num?)?.toDouble() ?? 300;
  double get _radius =>
      (widget.props['borderRadius'] as num?)?.toDouble() ?? 0;

  Set<Marker> get _markers {
    final raw = widget.props['markers'] as List?;
    if (raw == null) return {};
    return raw.whereType<Map>().map((m) {
      final lat = (m['lat'] as num?)?.toDouble() ?? 0.0;
      final lng = (m['lng'] as num?)?.toDouble() ?? 0.0;
      final title = m['title'] as String? ?? '';
      final snippet = m['snippet'] as String?;
      return Marker(
        markerId: MarkerId('$lat,$lng'),
        position: LatLng(lat, lng),
        infoWindow: InfoWindow(title: title, snippet: snippet),
      );
    }).toSet();
  }

  MapType get _mapType {
    switch (widget.props['mapType'] as String?) {
      case 'satellite': return MapType.satellite;
      case 'hybrid':    return MapType.hybrid;
      case 'terrain':   return MapType.terrain;
      default:          return MapType.normal;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget map = SizedBox(
      height: _height,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(_lat, _lng),
          zoom: _zoom,
        ),
        mapType: _mapType,
        markers: _markers,
        myLocationEnabled: widget.props['myLocationEnabled'] == true,
        zoomControlsEnabled: widget.props['zoomControls'] != false,
        scrollGesturesEnabled: widget.props['scrollEnabled'] != false,
        onMapCreated: (ctrl) => setState(() => _controller = ctrl),
      ),
    );

    if (_radius > 0) {
      map = ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: map,
      );
    }

    return map;
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [mapBuilder] under the type `"map"`.
void registerMapWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'map',
      builder: mapBuilder,
      defaultProps: const {
        'lat': 0.0,
        'lng': 0.0,
        'zoom': 12,
        'height': 300,
        'mapType': 'normal',
        'markers': [],
        'myLocationEnabled': false,
        'zoomControls': true,
        'scrollEnabled': true,
        'borderRadius': 0,
      },
    ),
    overwrite: true,
  );
}
