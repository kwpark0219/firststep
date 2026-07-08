import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:littlesteps/navigation/app_bottom_nav_bar.dart';
import 'package:littlesteps/navigation/main_shell.dart';
import 'package:littlesteps/theme/app_theme.dart';

void main() {
  testWidgets('shows all bottom tabs and switches between them', (
    WidgetTester tester,
  ) async {
    // Pumps MainShell directly (not LittleStepsApp/AuthGate) since the tab
    // shell itself doesn't need Supabase. Individual screens do real
    // Supabase queries now, so this only checks navigation, not screen
    // content — those queries fail gracefully (an error state) without a
    // live session, which is exactly what happens here.
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const MainShell()),
    );
    await tester.pump();

    for (final label in ['Home', 'Explore', 'Bookings', 'Messages', 'Profile']) {
      expect(
        find.descendant(
          of: find.byType(AppBottomNavBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }

    final exploreTab = find.descendant(
      of: find.byType(AppBottomNavBar),
      matching: find.text('Explore'),
    );
    await tester.tap(exploreTab);
    await tester.pump();

    final indexedStack = tester.widget<IndexedStack>(
      find.byType(IndexedStack),
    );
    expect(indexedStack.index, 1);
  });
}
