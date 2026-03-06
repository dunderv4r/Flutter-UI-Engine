import 'package:flutter/material.dart';
import '../../core/widget_registry.dart';

/// Builds an [AlertWidget].
/// 
/// Supported props:
/// - `type`: "info" (default), "success", "warning", "error"
/// - `title`: String
/// - `message`: String
/// - `dismissible`: bool (default false)
Widget alertBuilder(Map<String, dynamic> props, List<Widget> children) {
  return AlertWidget(
    type: props['type'] as String? ?? 'info',
    title: props['title'] as String?,
    message: props['message'] as String,
    dismissible: props['dismissible'] as bool? ?? false,
  );
}

void registerAlertWidget(WidgetRegistry registry) {
  registry.register(WidgetDefinition(
    type: 'alert',
    defaultProps: const {
      'type': 'info',
      'dismissible': false,
    },
    requiredProps: const ['message'],
    builder: alertBuilder,
  ));
}

class AlertWidget extends StatefulWidget {
  final String type;
  final String? title;
  final String message;
  final bool dismissible;

  const AlertWidget({
    super.key,
    required this.type,
    this.title,
    required this.message,
    this.dismissible = false,
  });

  @override
  State<AlertWidget> createState() => _AlertWidgetState();
}

class _AlertWidgetState extends State<AlertWidget> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    Color bgColor;
    Color iconColor;
    IconData icon;

    switch (widget.type) {
      case 'success':
        bgColor = const Color(0xFFE8F5E9);
        iconColor = const Color(0xFF4CAF50);
        icon = Icons.check_circle_outline;
        break;
      case 'warning':
        bgColor = const Color(0xFFFFF3E0);
        iconColor = const Color(0xFFFF9800);
        icon = Icons.warning_amber_outlined;
        break;
      case 'error':
        bgColor = const Color(0xFFFFEBEE);
        iconColor = const Color(0xFFF44336);
        icon = Icons.error_outline;
        break;
      case 'info':
      default:
        bgColor = const Color(0xFFE3F2FD);
        iconColor = const Color(0xFF2196F3);
        icon = Icons.info_outline;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: iconColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.title != null) ...[
                  Text(
                    widget.title!,
                    style: TextStyle(
                      color: iconColor.withValues(alpha: 0.8),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  widget.message,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (widget.dismissible)
            GestureDetector(
              onTap: () => setState(() => _dismissed = true),
              child: Icon(Icons.close, color: Colors.black54, size: 20),
            ),
        ],
      ),
    );
  }
}
