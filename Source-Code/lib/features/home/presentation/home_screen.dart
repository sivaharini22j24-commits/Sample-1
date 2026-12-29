import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (value) {
          if (value.skills.isEmpty) {
            return Center(
              child: FilledButton.icon(
                onPressed: () =>
                    ref.read(skillGraphProvider.notifier).loadSampleFlutterPath(),
                icon: const Icon(Icons.route),
                label: const Text('Load Flutter learning path'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Flutter learning path',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              for (final skill in value.recentlyAdded(limit: 8))
                Card(
                  child: ListTile(
                    title: Text(skill.name),
                    subtitle: Text(skill.category ?? skill.difficulty.label),
                    trailing: Icon(value.statusOf(skill.id).icon),
                    onTap: () => context.go(AppRoutes.skillDetail(skill.id)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
