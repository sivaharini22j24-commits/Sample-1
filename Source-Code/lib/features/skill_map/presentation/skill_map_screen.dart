import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:graphview/GraphView.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';

class SkillMapScreen extends ConsumerWidget {
  const SkillMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graphData = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning map'),
        actions: [
          IconButton(
            tooltip: 'View full learning sequence',
            onPressed: () => context.go(AppRoutes.learningPath),
            icon: const Icon(Icons.route_outlined),
          ),
        ],
      ),
      body: graphData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load the learning map.\n$error'),
          ),
        ),
        data: (value) {
          if (value.skills.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Your map is empty. Add skills and connect prerequisites '
                  'to see the learning sequence.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final nodes = {
            for (final skill in value.skills) skill.id: Node.Id(skill.id),
          };
          final graph = Graph()..isTree = false;
          graph.addNodes(nodes.values.toList());
          for (final link in value.links) {
            final prerequisite = nodes[link.prerequisiteId];
            final skill = nodes[link.skillId];
            if (prerequisite != null && skill != null) {
              graph.addEdge(prerequisite, skill);
            }
          }

          final colors = context.skillColors;
          final configuration = SugiyamaConfiguration()
            ..nodeSeparation = 28
            ..levelSeparation = 60
            ..orientation = SugiyamaConfiguration.ORIENTATION_TOP_BOTTOM;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _LegendItem(color: colors.understood, label: 'Understood'),
                    _LegendItem(color: colors.ready, label: 'Ready'),
                    _LegendItem(color: colors.locked, label: 'Locked'),
                  ],
                ),
              ),
              Expanded(
                child: GraphView.builder(
                  key: ValueKey(
                    Object.hashAll([
                      ...value.skills.map(
                        (skill) => Object.hash(skill.id, skill.isUnderstood),
                      ),
                      ...value.links.map(
                        (link) =>
                            Object.hash(link.skillId, link.prerequisiteId),
                      ),
                    ]),
                  ),
                  graph: graph,
                  algorithm: SugiyamaAlgorithm(configuration),
                  autoZoomToFit: true,
                  centerGraph: true,
                  paint: Paint()
                    ..color = colors.edgeDefault
                    ..strokeWidth = 2
                    ..style = PaintingStyle.stroke,
                  builder: (node) {
                    final id = node.key?.value;
                    final skill = id is String ? value.skillById(id) : null;
                    if (skill == null) return const SizedBox.shrink();
                    return _MapSkillNode(
                      skill: skill,
                      status: value.statusOf(skill.id),
                      prerequisiteCount: value
                          .prerequisiteIdsOf(skill.id)
                          .length,
                      onTap: () => context.go(AppRoutes.skillDetail(skill.id)),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Drag to explore • Tap a topic for details',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MapSkillNode extends StatelessWidget {
  const _MapSkillNode({
    required this.skill,
    required this.status,
    required this.prerequisiteCount,
    required this.onTap,
  });

  final Skill skill;
  final SkillStatus status;
  final int prerequisiteCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.skillColors;
    final (background, foreground) = switch (status) {
      SkillStatus.understood => (colors.understoodContainer, colors.understood),
      SkillStatus.ready => (colors.readyContainer, colors.ready),
      SkillStatus.locked => (colors.lockedContainer, colors.locked),
    };

    return SizedBox(
      width: 200,
      child: Card(
        color: background,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(status.icon, size: 18, color: foreground),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status.label,
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(color: foreground),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  skill.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  prerequisiteCount == 0
                      ? 'Starting topic'
                      : '$prerequisiteCount prerequisite'
                            '${prerequisiteCount == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
