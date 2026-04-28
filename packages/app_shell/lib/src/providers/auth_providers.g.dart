// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stream of Supabase [AuthState] changes.
///
/// Emits an empty stream when Supabase has not been initialized (e.g. in the
/// demo app), so consumers remain functional without an active Supabase project.

@ProviderFor(authStateStream)
final authStateStreamProvider = AuthStateStreamProvider._();

/// Stream of Supabase [AuthState] changes.
///
/// Emits an empty stream when Supabase has not been initialized (e.g. in the
/// demo app), so consumers remain functional without an active Supabase project.

final class AuthStateStreamProvider
    extends
        $FunctionalProvider<AsyncValue<AuthState>, AuthState, Stream<AuthState>>
    with $FutureModifier<AuthState>, $StreamProvider<AuthState> {
  /// Stream of Supabase [AuthState] changes.
  ///
  /// Emits an empty stream when Supabase has not been initialized (e.g. in the
  /// demo app), so consumers remain functional without an active Supabase project.
  AuthStateStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateStreamHash();

  @$internal
  @override
  $StreamProviderElement<AuthState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthState> create(Ref ref) {
    return authStateStream(ref);
  }
}

String _$authStateStreamHash() => r'4c22a720119aba21bcfab2e461b5abf21d09f45f';

/// The currently authenticated Supabase [User], or null when unauthenticated.
///
/// Falls back to the current session's user when the stream has not yet emitted.
/// Returns null in apps where Supabase is not initialized.

@ProviderFor(currentUser)
final currentUserProvider = CurrentUserProvider._();

/// The currently authenticated Supabase [User], or null when unauthenticated.
///
/// Falls back to the current session's user when the stream has not yet emitted.
/// Returns null in apps where Supabase is not initialized.

final class CurrentUserProvider extends $FunctionalProvider<User?, User?, User?>
    with $Provider<User?> {
  /// The currently authenticated Supabase [User], or null when unauthenticated.
  ///
  /// Falls back to the current session's user when the stream has not yet emitted.
  /// Returns null in apps where Supabase is not initialized.
  CurrentUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserHash();

  @$internal
  @override
  $ProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  User? create(Ref ref) {
    return currentUser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(User? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<User?>(value),
    );
  }
}

String _$currentUserHash() => r'9c838b7a850f66bedcd3e490158625731ea3a832';
