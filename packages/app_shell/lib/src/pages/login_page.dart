import 'package:flutter/material.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SupaEmailAuth(
                onSignInComplete: (response) {
                  context.go('/');
                },
                onSignUpComplete: (response) {
                  context.go('/');
                },
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  context.go('/');
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
