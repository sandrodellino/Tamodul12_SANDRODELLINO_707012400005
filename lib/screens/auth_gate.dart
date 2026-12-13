import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (_, snap) {
        final session = snap.data?.session ?? auth.currentSession;
        if (session == null) return const LoginScreen();
        // ValueKey(user.id): ganti akun => seluruh state kader lama dibuang.
        return HomeShell(key: ValueKey(session.user.id), user: session.user);
      },
    );
  }
}
