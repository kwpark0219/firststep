import 'package:flutter_test/flutter_test.dart';

import 'package:littlesteps/main.dart';
import 'package:littlesteps/navigation/app_bottom_nav_bar.dart';

void main() {
  testWidgets('shows bottom tabs and switches between them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LittleStepsApp());

    expect(
      find.text('Greeting, categories, and recommended teachers land here.'),
      findsOneWidget,
    );

    final exploreTab = find.descendant(
      of: find.byType(AppBottomNavBar),
      matching: find.text('Explore'),
    );
    await tester.tap(exploreTab);
    await tester.pumpAndSettle();

    expect(
      find.text('Search and filter by age, location, and when.'),
      findsOneWidget,
    );
  });
}
