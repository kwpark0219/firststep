import 'package:flutter/material.dart';

import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LittleStepsApp());
}

class LittleStepsApp extends StatelessWidget {
  const LittleStepsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LittleSteps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}
