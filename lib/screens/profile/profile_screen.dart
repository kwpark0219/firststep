import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Profile',
      subtitle: 'Account, children, and settings will live here.',
      icon: Icons.person_rounded,
    );
  }
}
