import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';

class SkillDetailScreen extends ConsumerWidget {
  const SkillDetailScreen({required this.skillId, super.key});

  final String skillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Skill')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (value) {
          final skill = value.skillById(skillId);
          if (skill == null) {
            return const Center(child: Text('Skill not found'));
          }
          final status = value.statusOf(skill.id);
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(skill.name, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Chip(label: Text(status.label)),
              const SizedBox(height: 16),
              Text(skill.description ?? 'No description'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: status == SkillStatus.locked
                    ? null
                    : () => ref
                        .read(skillGraphProvider.notifier)
                        .toggleUnderstood(skill),
                icon: Icon(skill.isUnderstood ? Icons.undo : Icons.check),
                label: Text(skill.isUnderstood
                    ? 'Mark as not understood'
                    : 'Mark as understood'),
              ),
            ],
          );
        },
      ),
    );
  }
}
