import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_graph.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/topological_sorter.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_form_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Path')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load your learning map.\n$error'),
          ),
        ),
        data: (value) => value.skills.isEmpty
            ? _EmptyDashboard(
                onAddSkill: () => showSkillFormSheet(context),
                onLoadSample: () => _loadSample(context, ref),
              )
            : _Dashboard(
                graph: value,
                onAddSkill: () => showSkillFormSheet(context),
                onOpenMentor: () => _openMentorChat(context),
              ),
      ),
    );
  }

  Future<void> _loadSample(BuildContext context, WidgetRef ref) async {
    try {
      final loaded = await ref
          .read(skillGraphProvider.notifier)
          .loadSampleFlutterPath();
      if (context.mounted && !loaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your learning map already has skills.'),
          ),
        );
      }
    } on Exception catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load the sample path: $error')),
        );
      }
    }
  }

  Future<void> _openMentorChat(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final phone = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Chat with a mentor'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mentor’s WhatsApp number',
              hintText: '+1 555 123 4567',
              helperText: 'Include the country code.',
            ),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 7 || digits.length > 15) {
                return 'Enter a valid number with country code';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  controller.text.replaceAll(RegExp(r'\D'), ''),
                );
              }
            },
            child: const Text('Open WhatsApp'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (phone == null || !context.mounted) return;

    final uri = Uri.https('wa.me', '/$phone', {
      'text': 'Hi, I would like guidance with my learning path.',
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        await Clipboard.setData(ClipboardData(text: uri.toString()));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'WhatsApp could not open. The chat link was copied.',
              ),
            ),
          );
        }
      }
    } on Exception catch (error) {
      await Clipboard.setData(ClipboardData(text: uri.toString()));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open WhatsApp ($error). Link copied.'),
          ),
        );
      }
    }
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.graph,
    required this.onAddSkill,
    required this.onOpenMentor,
  });

  final SkillGraph graph;
  final VoidCallback onAddSkill;
  final VoidCallback onOpenMentor;

  Skill? get recommendation {
    for (final skill in TopologicalSorter.sortAll(
      graph,
      excludeUnderstood: true,
    ).orderedSkills) {
      if (graph.statusOf(skill.id) == SkillStatus.ready) return skill;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.skillColors;
    final suggestedSkill = recommendation;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          'Learn the right skill in the right order.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Build your path one understood prerequisite at a time.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: colors.ready),
                    const SizedBox(width: 8),
                    Text(
                      'YOUR NEXT STEP',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  suggestedSkill?.name ??
                      (graph.understoodCount == graph.totalSkills
                          ? 'All skills understood!'
                          : 'No skill is ready just yet'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  suggestedSkill == null
                      ? (graph.understoodCount == graph.totalSkills
                            ? 'Add another skill to continue your learning journey.'
                            : 'Mark its prerequisites understood to unlock the next topic.')
                      : suggestedSkill.description ??
                            'This is the next available step in your learning order.',
                ),
                if (suggestedSkill != null) ...[
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () =>
                        context.go(AppRoutes.skillDetail(suggestedSkill.id)),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Continue learning'),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: InkWell(
            onTap: () => context.go(AppRoutes.progress),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your progress',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '${(graph.completionRate * 100).round()}%',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: graph.completionRate,
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${graph.understoodCount} of ${graph.totalSkills} skills understood'
                    ' • ${graph.readyToLearnSkills.length} ready to learn',
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Your learning tools',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        _ActionTile(
          icon: Icons.lightbulb_outline,
          title: 'Explore skills',
          subtitle: 'Search topics and mark what you understand',
          onTap: () => context.go(AppRoutes.skills),
        ),
        _ActionTile(
          icon: Icons.account_tree_outlined,
          title: 'Prerequisite map',
          subtitle: 'See how topics connect',
          onTap: () => context.go(AppRoutes.map),
        ),
        _ActionTile(
          icon: Icons.route_outlined,
          title: 'Learning sequence',
          subtitle: 'Follow the path from foundations onward',
          onTap: () => context.go(AppRoutes.learningPath),
        ),
        _ActionTile(
          icon: Icons.add_circle_outline,
          title: 'Add a skill',
          subtitle: 'Grow your learning map',
          onTap: onAddSkill,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onOpenMentor,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Ask a mentor on WhatsApp'),
        ),
      ],
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard({required this.onAddSkill, required this.onLoadSample});

  final VoidCallback onAddSkill;
  final VoidCallback onLoadSample;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_tree_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Start with the right foundations',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Add the skills you want to learn, connect prerequisites, '
                'and follow a clear path to mastery.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAddSkill,
                icon: const Icon(Icons.add),
                label: const Text('Add your first skill'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onLoadSample,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Explore a sample Flutter path'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
