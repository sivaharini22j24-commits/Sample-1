import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/database/app_database.dart';
import 'package:skill_prerequisite_map/core/providers/app_providers.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_tree, size: 72),
                const SizedBox(height: 20),
                Text('Skill Prerequisite Map',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                const Text(
                  'Organize skills, track prerequisites, and follow a clear learning path.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () async {
                    await AppDatabase.setOnboardingCompleted(
                      ref.read(databaseProvider),
                    );
                    if (context.mounted) context.go(AppRoutes.home);
                  },
                  child: const Text('Get started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
