import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Explore',
      subtitle: 'Search and filter by age, location, and when.',
      icon: Icons.search_rounded,
    );
  }
}
