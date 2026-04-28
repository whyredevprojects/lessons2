import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stream of Supabase [AuthState] changes.
///
/// Emits an empty stream when Supabase has not been initialized (e.g. in the
/// demo app), so consumers remain functional without an active Supabase project.
final authStateStreamProvider = StreamProvider<AuthState>((ref) {
  try {
    return Supabase.instance.client.auth.onAuthStateChange;
  } catch (_) {
    return const Stream.empty();
  }
});

/// The currently authenticated Supabase [User], or null when unauthenticated.
///
/// Falls back to the current session's user when the stream has not yet emitted.
/// Returns null in apps where Supabase is not initialized.
final currentUserProvider = Provider<User?>((ref) {
  final asyncState = ref.watch(authStateStreamProvider);
  try {
    return asyncState.valueOrNull?.session?.user ??
        Supabase.instance.client.auth.currentUser;
  } catch (_) {
    return null;
  }
});
