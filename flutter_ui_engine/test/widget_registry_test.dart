import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_engine/core/widget_registry.dart';

void main() {
  group('WidgetRegistry', () {
    late WidgetRegistry registry;

    setUp(() {
      // Use isolated registries for tests
      registry = WidgetRegistry();
    });

    test('registers and retrieves a WidgetDefinition', () {
      final def = WidgetDefinition(
        type: 'test_element',
        builder: (props, children) => const SizedBox(),
      );

      registry.register(def);

      expect(registry.has('test_element'), isTrue);
      expect(registry.getDefinition('test_element'), equals(def));
      expect(registry.get('test_element'), equals(def.builder));
      expect(registry.length, 1);
      expect(registry.registeredTypes, contains('test_element'));
    });

    test('registers multiple definitions', () {
      registry.registerAll([
        WidgetDefinition(type: 'a', builder: (p, c) => const SizedBox()),
        WidgetDefinition(type: 'b', builder: (p, c) => const SizedBox()),
      ]);

      expect(registry.length, 2);
      expect(registry.has('a'), isTrue);
      expect(registry.has('b'), isTrue);
    });

    test('registerBuilder convenience method', () {
      registry.registerBuilder('quick_type', (props, children) => const Text('Hi'));

      final def = registry.getDefinition('quick_type');
      expect(def, isNotNull);
      expect(def!.type, 'quick_type');
      expect(def.defaultProps, isEmpty);
      expect(def.requiredProps, isEmpty);
    });

    test('throws assertion error on duplicate type without overwrite', () {
      final def1 = WidgetDefinition(type: 'type', builder: (p, c) => const SizedBox());
      final def2 = WidgetDefinition(type: 'type', builder: (p, c) => const Text(''));

      registry.register(def1);
      
      expect(
        () => registry.register(def2), 
        throwsAssertionError,
      );
    });

    test('overrides existing type when overwrite is true', () {
      final def1 = WidgetDefinition(type: 'type', builder: (p, c) => const SizedBox());
      final def2 = WidgetDefinition(type: 'type', builder: (p, c) => const Text(''));

      registry.register(def1);
      registry.register(def2, overwrite: true);

      expect(registry.getDefinition('type'), equals(def2));
      expect(registry.length, 1);
    });

    test('missing type behavior returns null', () {
      expect(registry.has('missing'), isFalse);
      expect(registry.getDefinition('missing'), isNull);
      expect(registry.get('missing'), isNull);
    });

    test('unregister removes definition', () {
      registry.registerBuilder('temp', (p, c) => const SizedBox());
      expect(registry.has('temp'), isTrue);

      final removed = registry.unregister('temp');
      expect(removed, isTrue);
      expect(registry.has('temp'), isFalse);

      final removedAgain = registry.unregister('temp');
      expect(removedAgain, isFalse);
    });

    test('clear removes all definitions', () {
      registry.registerAll([
        WidgetDefinition(type: 'a', builder: (p, c) => const SizedBox()),
        WidgetDefinition(type: 'b', builder: (p, c) => const SizedBox()),
      ]);
      expect(registry.length, 2);

      registry.clear();
      expect(registry.length, 0);
      expect(registry.registeredTypes, isEmpty);
    });
  });
}
