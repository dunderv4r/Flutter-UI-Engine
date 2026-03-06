import '../../core/widget_registry.dart';

import 'text_widget.dart';
import 'heading_widget.dart';
import 'button_widget.dart';
import 'image_widget.dart';
import 'icon_widget.dart';
import 'blockquote_widget.dart';
import 'alert_widget.dart';

export 'text_widget.dart';
export 'heading_widget.dart';
export 'button_widget.dart';
export 'image_widget.dart';
export 'icon_widget.dart';
export 'blockquote_widget.dart';
export 'alert_widget.dart';

/// Registers all content widget builders with the given [registry].
///
/// Call this once during app initialisation — **after** [registerLayoutWidgets]
/// if both layout and content widgets are needed:
///
/// ```dart
/// void main() {
///   final registry = WidgetRegistry.instance;
///   registerLayoutWidgets(registry);
///   registerContentWidgets(registry);
///   runApp(const MyApp());
/// }
/// ```
///
/// Registered types: `text`, `heading`, `button`, `image`, `icon`, `blockquote`.
void registerContentWidgets(WidgetRegistry registry) {
  registerTextWidget(registry);
  registerHeadingWidget(registry);
  registerButtonWidget(registry);
  registerImageWidget(registry);
  registerIconWidget(registry);
  registerBlockquoteWidget(registry);
  registerAlertWidget(registry);
}
