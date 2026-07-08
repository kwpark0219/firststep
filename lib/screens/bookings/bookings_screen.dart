import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Bookings',
      subtitle: 'Upcoming and past classes, with reschedule options.',
      icon: Icons.calendar_month_rounded,
    );
  }
}
