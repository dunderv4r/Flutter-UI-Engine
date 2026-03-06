import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_engine/core/renderer.dart';
import 'package:flutter_ui_engine/core/widget_registry.dart';
import 'package:flutter_ui_engine/widgets/layout/layout_builders.dart';

void main() {
  group('Layout Builders', () {
    late WidgetRegistry registry;
    late UIRenderer renderer;

    setUp(() {
      registry = WidgetRegistry();
      registerLayoutWidgets(registry);
      renderer = UIRenderer(registry: registry);
      
      // Register a mock text widget for children tests
      registry.registerBuilder('text', (props, children) => Text(props['text'] as String));
    });

    testWidgets('container builds correctly with props', (WidgetTester tester) async {
      final json = {
        'type': 'container',
        'props': {
          'width': 200.0,
          'height': 150.0,
          'color': 0xFFFF0000, // Red
          'padding': 16.0,
          'margin': 8.0,
          'borderRadius': 12.0,
        },
        'children': [
          {'type': 'text', 'props': {'text': 'Inside Container'}}
        ]
      };

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: renderer.renderJson(json))));

      expect(find.text('Inside Container'), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('column builds correctly with spacing and alignment', (WidgetTester tester) async {
      final json = {
        'type': 'column',
        'props': {
          'spacing': 10.0,
          'mainAxisAlignment': 'center',
          'crossAxisAlignment': 'start',
        },
        'children': [
          {'type': 'text', 'props': {'text': 'Item 1'}},
          {'type': 'text', 'props': {'text': 'Item 2'}},
        ]
      };

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: renderer.renderJson(json))));

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('row builds correctly with spacing and alignment', (WidgetTester tester) async {
      final json = {
        'type': 'row',
        'props': {
          'spacing': 5.0,
          'mainAxisAlignment': 'spaceBetween',
          'crossAxisAlignment': 'center',
        },
        'children': [
          {'type': 'text', 'props': {'text': 'Left'}},
          {'type': 'text', 'props': {'text': 'Right'}},
        ]
      };

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: renderer.renderJson(json))));

      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);
      expect(find.byType(Row), findsWidgets);
    });

    testWidgets('spacer builds correctly', (WidgetTester tester) async {
      final json = {
        'type': 'row',
        'children': [
          {'type': 'text', 'props': {'text': 'Left'}},
          {'type': 'spacer', 'props': {'flex': 2}},
          {'type': 'text', 'props': {'text': 'Right'}},
        ]
      };

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: renderer.renderJson(json))));

      expect(find.byType(Expanded), findsOneWidget);
    });

    testWidgets('divider builds correctly with thickness and color', (WidgetTester tester) async {
      final json = {
        'type': 'column',
        'children': [
          {'type': 'text', 'props': {'text': 'Top'}},
          {'type': 'divider', 'props': {'thickness': 4.0, 'color': 0xFF00FF00, 'height': 20.0}},
          {'type': 'text', 'props': {'text': 'Bottom'}},
        ]
      };

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: renderer.renderJson(json))));

      expect(find.byType(Divider), findsOneWidget);
    });
  });
}
