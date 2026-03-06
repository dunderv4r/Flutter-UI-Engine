import 'package:flutter/material.dart';

import 'package:flutter_ui_engine/flutter_ui_engine.dart';
import 'package:flutter_ui_engine/widgets/layout/layout_builders.dart';
import 'package:flutter_ui_engine/widgets/content/content_widgets.dart';
import 'package:flutter_ui_engine/widgets/advanced/advanced_widgets.dart';

import 'playground/playground_screen.dart';

void main() {
  // Register all widgets before running the app.
  final reg = WidgetRegistry.instance;
  try { registerLayoutWidgets(reg); } catch (_) {}
  try { registerContentWidgets(reg); } catch (_) {}
  try { registerAdvancedWidgets(reg); } catch (_) {}

  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter UI Engine Playground',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const PlaygroundScreen(),
      },
    );
  }
}
