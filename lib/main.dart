import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/google_auth_config.dart';
import 'config/supabase_config.dart';
import 'screens/auth/auth_gate.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  await GoogleSignIn.instance.initialize(
    serverClientId: GoogleAuthConfig.webClientId,
  );
  runApp(const FirstStepApp());
}

final supabase = Supabase.instance.client;

class FirstStepApp extends StatelessWidget {
  const FirstStepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FirstStep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
