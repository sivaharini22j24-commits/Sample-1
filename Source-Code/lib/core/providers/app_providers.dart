import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

/// Opened SQLite database injected at startup via [ProviderScope.overrides].
final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError(
    'databaseProvider must be overridden in ProviderScope.',
  ),
);

/// Persisted onboarding completion flag injected at startup.
final onboardingCompletedProvider = Provider<bool>((ref) => false);
