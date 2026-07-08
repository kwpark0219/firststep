import 'package:flutter_test/flutter_test.dart';

import 'package:littlesteps/main.dart';
import 'package:littlesteps/navigation/app_bottom_nav_bar.dart';

void main() {
  testWidgets('shows bottom tabs and switches between them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LittleStepsApp());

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
