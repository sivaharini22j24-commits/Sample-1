import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';

class SkillMapScreen extends ConsumerWidget {
  const SkillMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Map')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (value) => value.skills.isEmpty
            ? const Center(child: Text('Load the sample path to view its map'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final skill in value.skills)
                    Card(
                      child: ListTile(
                        leading: Icon(value.statusOf(skill.id).icon),
                        title: Text(skill.name),
                        subtitle: Text(
                          value.prerequisitesOf(skill.id)
                              .map((item) => item.name)
                              .join(', '),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
