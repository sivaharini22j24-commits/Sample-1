import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/core/widgets/understood_toggle.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_graph.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_form_sheet.dart';

class SkillDetailScreen extends ConsumerWidget {
  const SkillDetailScreen({required this.skillId, super.key});

  final String skillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill details'),
        actions: [
          graph.maybeWhen(
            data: (value) {
              final skill = value.skillById(skillId);
              if (skill == null) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'edit') {
                    showSkillFormSheet(context, skill: skill);
                  } else if (action == 'delete') {
                    _confirmDelete(context, ref, skill);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit skill')),
                  PopupMenuItem(value: 'delete', child: Text('Delete skill')),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load this skill.\n$error'),
          ),
        ),
        data: (value) {
          final skill = value.skillById(skillId);
          if (skill == null) {
            return const Center(child: Text('This skill no longer exists.'));
          }
          final status = value.statusOf(skill.id);
          final prerequisites = value.prerequisitesOf(skill.id);
          final unlocks = value.skillsUnlockedBy(skill.id);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                skill.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(status.icon, size: 18),
                    label: Text(status.label),
                  ),
                  Chip(label: Text(skill.difficulty.label)),
                  if (skill.category != null)
                    Chip(label: Text(skill.category!)),
                ],
              ),
              if (skill.description?.isNotEmpty ?? false) ...[
                const SizedBox(height: 12),
                Text(
                  skill.description!,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
              const SizedBox(height: 20),
              if (status == SkillStatus.locked) ...[
                _LockedHint(
                  missingCount: value.missingPrerequisiteCount(skill.id),
                ),
                const SizedBox(height: 16),
              ],
              if (status != SkillStatus.locked) ...[
                UnderstoodToggle.pill(skill: skill),
                const SizedBox(height: 20),
              ],
              _SectionHeading(
                title: 'Prerequisites',
                action: TextButton.icon(
                  onPressed: () =>
                      _editPrerequisites(context, ref, value, skill),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Connect topics'),
                ),
              ),
              const SizedBox(height: 8),
              if (prerequisites.isEmpty)
                const _InfoCard(
                  icon: Icons.flag_outlined,
                  title: 'No prerequisites yet',
                  subtitle: 'This skill can be learned as a starting topic.',
                )
              else
                for (final prerequisite in prerequisites)
                  _RelatedSkillTile(
                    skill: prerequisite,
                    status: value.statusOf(prerequisite.id),
                    onTap: () =>
                        context.go(AppRoutes.skillDetail(prerequisite.id)),
                  ),
              const SizedBox(height: 20),
              const _SectionHeading(title: 'Unlocks next'),
              const SizedBox(height: 8),
              if (unlocks.isEmpty)
                const _InfoCard(
                  icon: Icons.emoji_events_outlined,
                  title: 'You’re at the end of this path',
                  subtitle: 'Add another skill and connect it to this topic.',
                )
              else
                for (final unlocked in unlocks)
                  _RelatedSkillTile(
                    skill: unlocked,
                    status: value.statusOf(unlocked.id),
                    onTap: () => context.go(AppRoutes.skillDetail(unlocked.id)),
                  ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () =>
                    context.go(AppRoutes.learningPathFor(skill.id)),
                icon: const Icon(Icons.route_outlined),
                label: const Text('View learning sequence'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editPrerequisites(
    BuildContext context,
    WidgetRef ref,
    SkillGraph graph,
    Skill skill,
  ) async {
    final selectedIds = await showDialog<Set<String>>(
      context: context,
      builder: (_) => _PrerequisitePicker(graph: graph, skill: skill),
    );
    if (selectedIds == null || !context.mounted) return;

    try {
      await ref
          .read(skillGraphProvider.notifier)
          .syncPrerequisitesForSkill(
            skillId: skill.id,
            selectedIds: selectedIds,
          );
    } on Exception catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update prerequisites: $error')),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Skill skill,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this skill?'),
        content: Text(
          '“${skill.name}” and its prerequisite connections will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(skillGraphProvider.notifier).deleteSkill(skill.id);
      if (context.mounted) context.go(AppRoutes.skills);
    } on Exception catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete skill: $error')),
        );
      }
    }
  }
}

class _PrerequisitePicker extends StatefulWidget {
  const _PrerequisitePicker({required this.graph, required this.skill});

  final SkillGraph graph;
  final Skill skill;

  @override
  State<_PrerequisitePicker> createState() => _PrerequisitePickerState();
}

class _PrerequisitePickerState extends State<_PrerequisitePicker> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = {...widget.graph.prerequisiteIdsOf(widget.skill.id)};
  }

  @override
  Widget build(BuildContext context) {
    final eligibleIds = {
      ...widget.graph.prerequisiteIdsOf(widget.skill.id),
      ...widget.graph
          .eligiblePrerequisitesFor(widget.skill.id)
          .map((candidate) => candidate.id),
    };
    final options =
        widget.graph.skills
            .where((candidate) => eligibleIds.contains(candidate.id))
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

    return AlertDialog(
      title: const Text('Connect prerequisites'),
      content: SizedBox(
        width: 420,
        child: options.isEmpty
            ? const Text('Add another skill before connecting prerequisites.')
            : ListView(
                shrinkWrap: true,
                children: [
                  const Text(
                    'Select every topic that should be understood first.',
                  ),
                  const SizedBox(height: 8),
                  for (final option in options)
                    CheckboxListTile(
                      value: _selectedIds.contains(option.id),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: Text(option.name),
                      subtitle: Text(widget.graph.statusOf(option.id).label),
                      onChanged: (selected) {
                        setState(() {
                          if (selected ?? false) {
                            _selectedIds.add(option.id);
                          } else {
                            _selectedIds.remove(option.id);
                          }
                        });
                      },
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, {..._selectedIds}),
          child: const Text('Save connections'),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?action,
      ],
    );
  }
}

class _RelatedSkillTile extends StatelessWidget {
  const _RelatedSkillTile({
    required this.skill,
    required this.status,
    required this.onTap,
  });

  final Skill skill;
  final SkillStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(status.icon),
        title: Text(skill.name),
        subtitle: Text(status.label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedHint extends StatelessWidget {
  const _LockedHint({required this.missingCount});

  final int missingCount;

  @override
  Widget build(BuildContext context) {
    final singular = missingCount == 1;
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.lock_outline),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Understand $missingCount prerequisite '
                '${singular ? 'topic' : 'topics'} before marking this skill.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
