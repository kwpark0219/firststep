import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../main.dart';
import '../../navigation/main_shell.dart';
import 'login_screen.dart';

/// Swaps between LoginScreen and MainShell based on Supabase auth state.
/// Signing in/out anywhere in the app (e.g. Profile's Log Out) is reflected
/// here automatically via the auth state stream — no manual navigation.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        supabase.auth.currentSession,
      ),
      builder: (context, snapshot) {
        final session = snapshot.data?.session;
        return session != null ? const MainShell() : const LoginScreen();
      },
    );
  }
}
