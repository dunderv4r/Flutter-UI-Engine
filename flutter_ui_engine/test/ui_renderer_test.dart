import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_engine/core/renderer.dart';
import 'package:flutter_ui_engine/core/widget_node.dart';
import 'package:flutter_ui_engine/core/widget_registry.dart';

void main() {
  group('UIRenderer', () {
    late WidgetRegistry registry;
    late UIRenderer renderer;

    setUp(() {
      registry = WidgetRegistry();
      renderer = UIRenderer(registry: registry);

      // Register mock definitions
      registry.register(WidgetDefinition(
        type: 'text',
        defaultProps: const {'text': '', 'fontSize': 14.0},
        builder: (props, children) {
          return Text(
            props['text'] as String,
            style: TextStyle(fontSize: (props['fontSize'] as num).toDouble()),
          );
        },
      ));

      registry.register(WidgetDefinition(
        type: 'container',
        defaultProps: const {'color': 0xFFFFFFFF},
        builder: (props, children) {
          return Container(
            color: Color(props['color'] as int),
            child: Column(children: children),
          );
        },
      ));

      registry.register(WidgetDefinition(
        type: 'image',
        requiredProps: const ['url'],
        defaultProps: const {'width': 100.0, 'height': 100.0},
        builder: (props, children) {
          return SizedBox(
            width: (props['width'] as num).toDouble(),
            height: (props['height'] as num).toDouble(),
            child: Text('Image: ${props['url']}'),
          );
        },
      ));
    });

    testWidgets('basic JSON rendering with defaults', (WidgetTester tester) async {
      final json = {
        'type': 'text',
        'props': {'text': 'Hello Unit Tests'},
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      final textFinder = find.text('Hello Unit Tests');
      expect(textFinder, findsOneWidget);

      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.style?.fontSize, 14.0); // Derived from default
    });

    testWidgets('prop merging allows node to override defaults', (WidgetTester tester) async {
      final json = {
        'type': 'text',
        'props': {'text': 'Overridden', 'fontSize': 24.0},
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      final textWidget = tester.widget<Text>(find.text('Overridden'));
      expect(textWidget.style?.fontSize, 24.0);
    });

    testWidgets('nested rendering', (WidgetTester tester) async {
      final json = {
        'type': 'container',
        'props': {'color': 0xFFFF0000},
        'children': [
          {'type': 'text', 'props': {'text': 'Child 1'}},
          {
            'type': 'container',
            'children': [
              {'type': 'text', 'props': {'text': 'Child 2'}}
            ]
          }
        ]
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      expect(find.text('Child 1'), findsOneWidget);
      expect(find.text('Child 2'), findsOneWidget);
    });

    testWidgets('fallback on unknown type', (WidgetTester tester) async {
      final json = {
        'type': 'unknown_widget',
        'props': {}
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Engine error widget should be rendered
      expect(find.textContaining('Unknown widget type'), findsOneWidget);
      expect(find.textContaining('unknown_widget'), findsOneWidget);
    });

    testWidgets('fallback on missing required prop', (WidgetTester tester) async {
      final json = {
        'type': 'image',
        'props': {} // Missing required 'url'
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      // Engine error widget should be rendered
      expect(find.textContaining('missing required prop'), findsOneWidget);
      expect(find.textContaining('image'), findsOneWidget);
      expect(find.textContaining('"url"'), findsOneWidget);
    });

    testWidgets('successful rendering with all required props', (WidgetTester tester) async {
      final json = {
        'type': 'image',
        'props': {'url': 'https://example.com/img.png'}
      };

      final widget = renderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      expect(find.text('Image: https://example.com/img.png'), findsOneWidget);
    });

    testWidgets('custom errorWidgetBuilder allows overriding error appearance', (WidgetTester tester) async {
      final customRenderer = UIRenderer(
        registry: registry,
        errorWidgetBuilder: (type, props) => Text('CUSTOM_ERROR: $type'),
      );

      final json = {'type': 'alien_type'};
      final widget = customRenderer.renderJson(json);

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

      expect(find.text('CUSTOM_ERROR: alien_type'), findsOneWidget);
    });
  });
}
