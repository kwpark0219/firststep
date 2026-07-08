import 'package:flutter/material.dart';

import '../../widgets/placeholder_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Messages',
      subtitle: 'Conversations with teachers show up here.',
      icon: Icons.chat_bubble_rounded,
    );
  }
}
