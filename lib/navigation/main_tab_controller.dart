import 'package:flutter/material.dart';

/// Lets a tab's content (e.g. Bookings' "+ New Booking") switch the active
/// bottom-nav tab without needing its own Navigator route.
class MainTabController extends InheritedWidget {
  const MainTabController({
    super.key,
    required this.goToTab,
    required super.child,
  });

  final ValueChanged<int> goToTab;

  static MainTabController of(BuildContext context) {
    final controller = context
        .dependOnInheritedWidgetOfExactType<MainTabController>();
    assert(controller != null, 'No MainTabController found in context');
    return controller!;
  }

  @override
  bool updateShouldNotify(MainTabController oldWidget) =>
      goToTab != oldWidget.goToTab;
}
