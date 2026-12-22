import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

void main() {
  testWidgets('bridges the Material theme and localizations for legacy widgets', (tester) async {
    final theme = material_ui.ThemeData(
      colorScheme: material_ui.ColorScheme.fromSeed(
        seedColor: const material_ui.Color(0xFF123456),
      ),
    );
    material_ui.Color? bridgedPrimaryColor;
    legacy.MaterialLocalizations? bridgedLocalizations;

    await tester.pumpWidget(
      material_ui.MaterialApp(
        theme: theme,
        home: const material_ui.SizedBox.shrink(),
        // Keep this test exercising the temporary migration bridge.
        // ignore: deprecated_member_use
        builder: (_, child) => material_ui.MaterialUiCompatibilityBridge(
          child: legacy.Builder(
            builder: (context) {
              bridgedPrimaryColor = legacy.Theme.of(context).colorScheme.primary;
              bridgedLocalizations = legacy.MaterialLocalizations.of(context);
              return child ?? const legacy.SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(bridgedPrimaryColor, theme.colorScheme.primary);
    expect(bridgedLocalizations, isNotNull);
  });
}