import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:littlesteps/navigation/app_bottom_nav_bar.dart';
import 'package:littlesteps/navigation/main_shell.dart';
import 'package:littlesteps/theme/app_theme.dart';

void main() {
  testWidgets('shows bottom tabs and switches between them', (
    WidgetTester tester,
  ) async {
    // Pumps MainShell directly (not LittleStepsApp/AuthGate) since the tab
    // shell doesn't depend on Supabase being initialized.
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const MainShell()),
    );

    expect(find.text('Hi, Soo Ah 👋'), findsOneWidget);

    final exploreTab = find.descendant(
      of: find.byType(AppBottomNavBar),
      matching: find.text('Explore'),
    );
    await tester.tap(exploreTab);
    await tester.pumpAndSettle();

    expect(find.text('Search classes or teachers'), findsOneWidget);
    expect(find.text('All Categories'), findsOneWidget);
  });
}
