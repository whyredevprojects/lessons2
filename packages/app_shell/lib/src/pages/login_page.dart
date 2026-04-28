import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ui/ui.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoginScreen(
      onClose: () => context.pop(),
      onSignInWithApple: () => _signInWithOAuth(context, OAuthProvider.apple),
      onSignInWithGoogle: () =>
          _signInWithOAuth(context, OAuthProvider.google),
      onSignInWithEmail: (email, password) =>
          _signInWithEmail(context, email, password),
      onRegisterWithEmail: (email, password) =>
          _registerWithEmail(context, email, password),
    );
  }

  Future<void> _signInWithOAuth(
    BuildContext context,
    OAuthProvider provider,
  ) async {
    final client = _supabase;
    if (client == null) {
      _showError(context, 'Authentication not available.');
      return;
    }
    try {
      await client.auth.signInWithOAuth(provider);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) _showError(context, e.toString());
    }
  }

  Future<void> _signInWithEmail(
    BuildContext context,
    String email,
    String password,
  ) async {
    final client = _supabase;
    if (client == null) {
      _showError(context, 'Authentication not available.');
      return;
    }
    try {
      await client.auth.signInWithPassword(email: email, password: password);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) _showError(context, e.toString());
    }
  }

  Future<void> _registerWithEmail(
    BuildContext context,
    String email,
    String password,
  ) async {
    final client = _supabase;
    if (client == null) {
      _showError(context, 'Authentication not available.');
      return;
    }
    try {
      await client.auth.signUp(email: email, password: password);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check your email to confirm your account.'),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) _showError(context, e.toString());
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
