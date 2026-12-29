import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/topological_sorter.dart';

class LearningPathScreen extends ConsumerWidget {
  const LearningPathScreen({this.initialTargetSkillId, super.key});

  final String? initialTargetSkillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Learning Path')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (value) {
          final sequence = initialTargetSkillId == null
              ? TopologicalSorter.sortAll(value)
              : TopologicalSorter.learningOrderForTarget(
                  graph: value,
                  targetSkillId: initialTargetSkillId!,
                );
          if (sequence.isEmpty) {
            return const Center(child: Text('No learning steps yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sequence.orderedSkills.length,
            itemBuilder: (context, index) {
              final skill = sequence.orderedSkills[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(skill.name),
                subtitle: Text(skill.difficulty.label),
              );
            },
          );
        },
      ),
    );
  }
}
