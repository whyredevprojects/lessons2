import 'package:data_models/data_models.dart';

/// Retry policy for the root `ProviderScope`.
///
/// Riverpod 3 retries failed async providers by default with exponential
/// backoff, which is great for transient errors but turns a permanent miss
/// (the id never existed / no longer exists) into a 10–30 s "loading" hang.
/// This policy bails out immediately on [ContentNotFoundException] and on
/// programming errors ([Error]), and applies a modest exponential backoff
/// to everything else.
Duration? appRetry(int retryCount, Object error) {
  if (error is ContentNotFoundException) return null;
  if (error is Error) return null;
  if (retryCount >= 5) return null;
  return Duration(milliseconds: 200 * (1 << retryCount));
}
