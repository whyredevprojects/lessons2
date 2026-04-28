import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_providers.g.dart';

/// Stream of Supabase [AuthState] changes.
///
/// Emits an empty stream when Supabase has not been initialized (e.g. in the
/// demo app), so consumers remain functional without an active Supabase project.
@riverpod
Stream<AuthState> authStateStream(Ref ref) {
  try {
    return Supabase.instance.client.auth.onAuthStateChange;
  } catch (_) {
    return const Stream.empty();
  }
}

/// The currently authenticated Supabase [User], or null when unauthenticated.
///
/// Falls back to the current session's user when the stream has not yet emitted.
/// Returns null in apps where Supabase is not initialized.
@riverpod
User? currentUser(Ref ref) {
  final asyncState = ref.watch(authStateStreamProvider);
  try {
    return asyncState.value?.session?.user ??
        Supabase.instance.client.auth.currentUser;
  } catch (_) {
    return null;
  }
}
