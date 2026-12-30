import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/core/widgets/understood_toggle.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/topological_sorter.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';

class LearningPathScreen extends ConsumerWidget {
  const LearningPathScreen({this.initialTargetSkillId, super.key});

  final String? initialTargetSkillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning sequence'),
        actions: [
          if (initialTargetSkillId != null)
            IconButton(
              tooltip: 'View all skills',
              onPressed: () => context.go(AppRoutes.learningPath),
              icon: const Icon(Icons.account_tree_outlined),
            ),
        ],
      ),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not build this learning sequence.\n$error'),
          ),
        ),
        data: (value) {
          final targetSkill = initialTargetSkillId == null
              ? null
              : value.skillById(initialTargetSkillId!);
          final sequence = initialTargetSkillId == null
              ? TopologicalSorter.sortAll(value)
              : TopologicalSorter.learningOrderForTarget(
                  graph: value,
                  targetSkillId: initialTargetSkillId!,
                );
          if (sequence.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No learning steps yet. Add skills and connect their '
                  'prerequisites to build a path.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                targetSkill == null
                    ? 'Follow the order from foundations to advanced topics.'
                    : 'Learn these topics in order to reach ${targetSkill.name}.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              for (
                var index = 0;
                index < sequence.orderedSkills.length;
                index++
              )
                _SequenceStep(
                  skill: sequence.orderedSkills[index],
                  index: index,
                  isLast: index == sequence.orderedSkills.length - 1,
                  status: value.statusOf(sequence.orderedSkills[index].id),
                  onTap: () => context.go(
                    AppRoutes.skillDetail(sequence.orderedSkills[index].id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SequenceStep extends StatelessWidget {
  const _SequenceStep({
    required this.skill,
    required this.index,
    required this.isLast,
    required this.status,
    required this.onTap,
  });

  final Skill skill;
  final int index;
  final bool isLast;
  final SkillStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.skillColors;
    final color = switch (status) {
      SkillStatus.understood => colors.understood,
      SkillStatus.ready => colors.ready,
      SkillStatus.locked => colors.locked,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: color,
                  foregroundColor: Theme.of(context).colorScheme.surface,
                  child: status == SkillStatus.understood
                      ? const Icon(Icons.check, size: 18)
                      : Text('${index + 1}'),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              skill.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Icon(status.icon, color: color, size: 20),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${skill.difficulty.label}'
                        '${skill.category == null ? '' : ' • ${skill.category}'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (skill.description?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 8),
                        Text(
                          skill.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (status != SkillStatus.locked) ...[
                        const SizedBox(height: 12),
                        UnderstoodToggle.checkbox(
                          skill: skill,
                          showFeedback: false,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
