import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:arrow_flow/main.dart';
import 'package:arrow_flow/services/settings_controller.dart';

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await SettingsController.instance.setDarkMode(false);
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  testWidgets('Arrow Flow app opens the home screen', (tester) async {
    await tester.pumpWidget(const ArrowFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('Arrow Flow'), findsOneWidget);
    expect(find.text('Select Level'), findsOneWidget);
  });

  testWidgets('home navigation opens level selection', (tester) async {
    await tester.pumpWidget(const ArrowFlowApp());
    await tester.pumpAndSettle();

    final selectLevel = find.widgetWithText(OutlinedButton, 'Select Level');
    await tester.ensureVisible(selectLevel);
    await tester.tap(selectLevel);
    await tester.pumpAndSettle();

    expect(find.text('Select Level'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('settings switches the application to dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(const ArrowFlowApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
