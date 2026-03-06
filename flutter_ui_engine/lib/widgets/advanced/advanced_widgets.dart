import '../../core/widget_registry.dart';

import 'carousel_widget.dart';
import 'gallery_widget.dart';
import 'tabs_widget.dart';
import 'accordion_widget.dart';
import 'video_widget.dart';
import 'map_widget.dart';

export 'carousel_widget.dart';
export 'gallery_widget.dart';
export 'tabs_widget.dart';
export 'accordion_widget.dart';
export 'video_widget.dart';
export 'map_widget.dart';

/// Registers all advanced widget builders with the given [registry].
///
/// ```dart
/// void main() {
///   final registry = WidgetRegistry.instance;
///   registerLayoutWidgets(registry);
///   registerContentWidgets(registry);
///   registerAdvancedWidgets(registry);
///   runApp(const MyApp());
/// }
/// ```
///
/// Registered types: `carousel`, `gallery`, `tabs`, `accordion`, `video`, `map`.
///
/// > **Note:** `map` requires a Google Maps API key configured in the platform
/// > manifests before it will render.
void registerAdvancedWidgets(WidgetRegistry registry) {
  registerCarouselWidget(registry);
  registerGalleryWidget(registry);
  registerTabsWidget(registry);
  registerAccordionWidget(registry);
  registerVideoWidget(registry);
  registerMapWidget(registry);
}
